import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/trip.dart';
import '../../models/truck.dart';
import '../../models/vendor.dart';
import '../../widgets/ui.dart';

class TripFormScreen extends StatefulWidget {
  final Trip? trip;
  const TripFormScreen({super.key, this.trip});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _material;
  late TextEditingController _quantity;
  late TextEditingController _amount;
  late TextEditingController _notes;

  DateTime _date = DateTime.now();
  int? _truckId;
  int? _vendorId;

  List<Truck> _trucks = [];
  List<Vendor> _vendors = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    _material = TextEditingController(text: t?.material ?? '');
    _quantity = TextEditingController(text: t?.quantity?.toString() ?? '');
    _amount = TextEditingController(text: t?.amount.toString() ?? '');
    _notes = TextEditingController(text: t?.notes ?? '');
    if (t != null) {
      _date = DateTime.parse(t.date);
      _truckId = t.truckId;
      _vendorId = t.vendorId;
    }
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final trucks = await DbHelper.instance.getTrucks();
    final vendors = await DbHelper.instance.getVendors();
    setState(() {
      _trucks = trucks;
      _vendors = vendors;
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
    if (_truckId == null || _vendorId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select truck and vendor')));
      return;
    }
    final trip = Trip(
      id: widget.trip?.id,
      date: DateFormat('yyyy-MM-dd').format(_date),
      truckId: _truckId!,
      vendorId: _vendorId!,
      material: _material.text.trim().isEmpty ? null : _material.text.trim(),
      quantity:
          _quantity.text.trim().isEmpty ? null : double.tryParse(_quantity.text.trim()),
      amount: double.parse(_amount.text.trim()),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    if (widget.trip == null) {
      await DbHelper.instance.insertTrip(trip);
    } else {
      await DbHelper.instance.updateTrip(trip);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (await confirmDelete(context, title: 'Delete trip?')) {
      await DbHelper.instance.deleteTrip(widget.trip!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.trip != null;
    final title = editing ? 'Edit Trip' : 'Add Trip';

    if (_loading) {
      return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: const Center(child: CircularProgressIndicator()));
    }
    if (_trucks.isEmpty || _vendors.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: EmptyState(
          icon: Icons.info_outline_rounded,
          title: _trucks.isEmpty ? 'No trucks yet' : 'No vendors yet',
          message: _trucks.isEmpty
              ? 'Add at least one truck (Trucks section) before logging a trip.'
              : 'Add at least one vendor (Vendors section) before logging a trip.',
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
            AppDropdownField<int>(
              label: 'Vendor',
              required: true,
              value: _vendorId,
              hint: 'Select vendor',
              items: _vendors
                  .map((v) => DropdownMenuItem(value: v.id, child: Text(v.name)))
                  .toList(),
              onChanged: (v) => setState(() => _vendorId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: _material,
                label: 'Material type',
                hint: 'e.g. Sand, Bricks (optional)'),
            const SizedBox(height: 16),
            AppTextField(
                controller: _quantity,
                label: 'Quantity',
                hint: 'Tons / loads (optional)',
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            const SizedBox(height: 16),
            AppTextField(
              controller: _amount,
              label: 'Trip amount / price charged',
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
                controller: _notes, label: 'Notes', hint: 'Optional', maxLines: 3),
            const SizedBox(height: 28),
            FilledButton(onPressed: _save, child: Text(editing ? 'Save changes' : 'Save trip')),
          ],
        ),
      ),
    );
  }
}
