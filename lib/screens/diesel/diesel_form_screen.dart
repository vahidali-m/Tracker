import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/diesel_expense.dart';
import '../../models/truck.dart';
import '../../widgets/ui.dart';

class DieselFormScreen extends StatefulWidget {
  final DieselExpense? expense;
  const DieselFormScreen({super.key, this.expense});

  @override
  State<DieselFormScreen> createState() => _DieselFormScreenState();
}

class _DieselFormScreenState extends State<DieselFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _cost;
  late TextEditingController _liters;
  late TextEditingController _notes;

  DateTime _date = DateTime.now();
  int? _truckId;

  List<Truck> _trucks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _cost = TextEditingController(text: e?.cost.toString() ?? '');
    _liters = TextEditingController(text: e?.liters?.toString() ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    if (e != null) {
      _date = DateTime.parse(e.date);
      _truckId = e.truckId;
    }
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final trucks = await DbHelper.instance.getTrucks();
    setState(() {
      _trucks = trucks;
      _loading = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_truckId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select a truck')));
      return;
    }
    final expense = DieselExpense(
      id: widget.expense?.id,
      date: DateFormat('yyyy-MM-dd').format(_date),
      truckId: _truckId!,
      cost: double.parse(_cost.text.trim()),
      liters: _liters.text.trim().isEmpty ? null : double.tryParse(_liters.text.trim()),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    if (widget.expense == null) {
      await DbHelper.instance.insertDiesel(expense);
    } else {
      await DbHelper.instance.updateDiesel(expense);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (await confirmDelete(context, title: 'Delete diesel entry?')) {
      await DbHelper.instance.deleteDiesel(widget.expense!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.expense != null;
    final title = editing ? 'Edit Diesel Entry' : 'Add Diesel Entry';

    if (_loading) {
      return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: const Center(child: CircularProgressIndicator()));
    }
    if (_trucks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const EmptyState(
          icon: Icons.info_outline_rounded,
          title: 'No trucks yet',
          message: 'Add at least one truck (Trucks section) before logging diesel.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: editing
            ? [IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete)]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            AppDateField(label: 'Date', value: _date, onTap: _pickDate),
            const SizedBox(height: 16),
            AppDropdownField<int>(
              label: 'Truck',
              required: true,
              value: _truckId,
              hint: 'Select truck',
              items: _trucks
                  .map((t) => DropdownMenuItem(value: t.id, child: Text(t.displayName)))
                  .toList(),
              onChanged: (v) => setState(() => _truckId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _cost,
              label: 'Diesel cost (₹)',
              required: true,
              hint: '0',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: _liters,
                label: 'Liters filled',
                hint: 'Optional',
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 16),
            AppTextField(
                controller: _notes, label: 'Notes', hint: 'Optional', maxLines: 3),
            const SizedBox(height: 28),
            FilledButton(
                onPressed: _save,
                child: Text(editing ? 'Save changes' : 'Save entry')),
          ],
        ),
      ),
    );
  }
}
