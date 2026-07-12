import 'package:flutter/material.dart';
import '../../db/db_helper.dart';
import '../../models/borrow_vendor.dart';
import '../../widgets/ui.dart';

class BorrowVendorFormScreen extends StatefulWidget {
  final BorrowVendor? borrowVendor;
  const BorrowVendorFormScreen({super.key, this.borrowVendor});

  @override
  State<BorrowVendorFormScreen> createState() => _BorrowVendorFormScreenState();
}

class _BorrowVendorFormScreenState extends State<BorrowVendorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name;
  late TextEditingController _phone;
  late TextEditingController _address;
  late TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final v = widget.borrowVendor;
    _name = TextEditingController(text: v?.name ?? '');
    _phone = TextEditingController(text: v?.phone ?? '');
    _address = TextEditingController(text: v?.address ?? '');
    _notes = TextEditingController(text: v?.notes ?? '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final v = BorrowVendor(
      id: widget.borrowVendor?.id,
      name: _name.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    if (widget.borrowVendor == null) {
      await DbHelper.instance.insertBorrowVendor(v);
    } else {
      await DbHelper.instance.updateBorrowVendor(v);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (await confirmDelete(context, title: 'Delete borrow-vendor?')) {
      await DbHelper.instance.deleteBorrowVendor(widget.borrowVendor!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.borrowVendor != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Borrow Vendor' : 'Add Borrow Vendor'),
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
              controller: _name,
              label: 'Name',
              required: true,
              hint: 'Supplier name',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: _phone,
                label: 'Phone number',
                hint: 'Optional',
                keyboardType: TextInputType.phone),
            const SizedBox(height: 16),
            AppTextField(
                controller: _address, label: 'Address', hint: 'Optional', maxLines: 2),
            const SizedBox(height: 16),
            AppTextField(
                controller: _notes, label: 'Notes', hint: 'Optional', maxLines: 3),
            const SizedBox(height: 28),
            FilledButton(
                onPressed: _save,
                child: Text(editing ? 'Save changes' : 'Save supplier')),
          ],
        ),
      ),
    );
  }
}
