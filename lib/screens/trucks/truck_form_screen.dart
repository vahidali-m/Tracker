import 'package:flutter/material.dart';
import '../../db/db_helper.dart';
import '../../models/truck.dart';
import '../../widgets/ui.dart';

class TruckFormScreen extends StatefulWidget {
  final Truck? truck;
  const TruckFormScreen({super.key, this.truck});

  @override
  State<TruckFormScreen> createState() => _TruckFormScreenState();
}

class _TruckFormScreenState extends State<TruckFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _number;
  late TextEditingController _name;
  late TextEditingController _driver;

  @override
  void initState() {
    super.initState();
    final t = widget.truck;
    _number = TextEditingController(text: t?.truckNumber ?? '');
    _name = TextEditingController(text: t?.truckName ?? '');
    _driver = TextEditingController(text: t?.driverName ?? '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final truck = Truck(
      id: widget.truck?.id,
      truckNumber: _number.text.trim(),
      truckName: _name.text.trim().isEmpty ? null : _name.text.trim(),
      driverName: _driver.text.trim().isEmpty ? null : _driver.text.trim(),
    );
    if (widget.truck == null) {
      await DbHelper.instance.insertTruck(truck);
    } else {
      await DbHelper.instance.updateTruck(truck);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (await confirmDelete(context,
        title: 'Delete truck?',
        message:
            'This cannot be undone. Existing trips / diesel entries referencing this truck will keep the old truck id.')) {
      await DbHelper.instance.deleteTruck(widget.truck!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.truck != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Truck' : 'Add Truck'),
        actions: editing
            ? [IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete)]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            AppTextField(
              controller: _number,
              label: 'Truck number / registration',
              required: true,
              hint: 'e.g. MH12 AB 1234',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: _name, label: 'Nickname', hint: 'Optional'),
            const SizedBox(height: 16),
            AppTextField(
                controller: _driver, label: 'Driver name', hint: 'Optional'),
            const SizedBox(height: 28),
            FilledButton(
                onPressed: _save,
                child: Text(editing ? 'Save changes' : 'Save truck')),
          ],
        ),
      ),
    );
  }
}
