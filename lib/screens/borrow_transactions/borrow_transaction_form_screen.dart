import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/borrow_transaction.dart';
import '../../models/borrow_vendor.dart';
import '../../models/truck.dart';
import '../../widgets/ui.dart';

class BorrowTransactionFormScreen extends StatefulWidget {
  final BorrowTransaction? txn;
  const BorrowTransactionFormScreen({super.key, this.txn});

  @override
  State<BorrowTransactionFormScreen> createState() =>
      _BorrowTransactionFormScreenState();
}

class _BorrowTransactionFormScreenState
    extends State<BorrowTransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _material;
  late TextEditingController _quantity;
  late TextEditingController _cost;
  late TextEditingController _notes;

  DateTime _date = DateTime.now();
  int? _borrowVendorId;
  int? _truckId;

  List<BorrowVendor> _vendors = [];
  List<Truck> _trucks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final t = widget.txn;
    _material = TextEditingController(text: t?.material ?? '');
    _quantity = TextEditingController(text: t?.quantity?.toString() ?? '');
    _cost = TextEditingController(text: t?.cost.toString() ?? '');
    _notes = TextEditingController(text: t?.notes ?? '');
    if (t != null) {
      _date = DateTime.parse(t.date);
      _borrowVendorId = t.borrowVendorId;
      _truckId = t.truckId;
    }
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final vendors = await DbHelper.instance.getBorrowVendors();
    final trucks = await DbHelper.instance.getTrucks();
    setState(() {
      _vendors = vendors;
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
    if (_borrowVendorId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select a borrow-vendor')));
      return;
    }
    final txn = BorrowTransaction(
      id: widget.txn?.id,
      date: DateFormat('yyyy-MM-dd').format(_date),
      borrowVendorId: _borrowVendorId!,
      material: _material.text.trim().isEmpty ? null : _material.text.trim(),
      quantity:
          _quantity.text.trim().isEmpty ? null : double.tryParse(_quantity.text.trim()),
      cost: double.parse(_cost.text.trim()),
      truckId: _truckId,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    if (widget.txn == null) {
      await DbHelper.instance.insertBorrowTransaction(txn);
    } else {
      await DbHelper.instance.updateBorrowTransaction(txn);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (await confirmDelete(context, title: 'Delete borrow transaction?')) {
      await DbHelper.instance.deleteBorrowTransaction(widget.txn!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.txn != null;
    final title = editing ? 'Edit Borrow Transaction' : 'Add Borrow Transaction';

    if (_loading) {
      return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: const Center(child: CircularProgressIndicator()));
    }
    if (_vendors.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const EmptyState(
          icon: Icons.info_outline_rounded,
          title: 'No borrow-vendors yet',
          message:
              'Add at least one borrow-vendor (Borrow Vendors section) before logging a transaction.',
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
              label: 'Borrow vendor',
              required: true,
              value: _borrowVendorId,
              hint: 'Select supplier',
              items: _vendors
                  .map((v) => DropdownMenuItem(value: v.id, child: Text(v.name)))
                  .toList(),
              onChanged: (v) => setState(() => _borrowVendorId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: _material,
                label: 'Material type',
                hint: 'e.g. Cement (optional)'),
            const SizedBox(height: 16),
            AppTextField(
                controller: _quantity,
                label: 'Quantity',
                hint: 'Optional',
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 16),
            AppTextField(
              controller: _cost,
              label: 'Cost paid to borrow-vendor',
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
            AppDropdownField<int?>(
              label: 'Truck used to fetch',
              value: _truckId,
              hint: 'None',
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('None')),
                ..._trucks.map((t) =>
                    DropdownMenuItem<int?>(value: t.id, child: Text(t.displayName))),
              ],
              onChanged: (v) => setState(() => _truckId = v),
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: _notes, label: 'Notes', hint: 'Optional', maxLines: 3),
            const SizedBox(height: 28),
            FilledButton(
                onPressed: _save,
                child: Text(editing ? 'Save changes' : 'Save transaction')),
          ],
        ),
      ),
    );
  }
}
