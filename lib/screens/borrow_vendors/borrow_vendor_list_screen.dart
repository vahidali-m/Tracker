import 'package:flutter/material.dart';
import '../../db/db_helper.dart';
import '../../models/borrow_vendor.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'borrow_vendor_form_screen.dart';
import 'borrow_vendor_detail_screen.dart';

class BorrowVendorListScreen extends StatefulWidget {
  const BorrowVendorListScreen({super.key});

  @override
  State<BorrowVendorListScreen> createState() => _BorrowVendorListScreenState();
}

class _BorrowVendorListScreenState extends State<BorrowVendorListScreen> {
  List<BorrowVendor> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await DbHelper.instance.getBorrowVendors();
    if (mounted) setState(() => _items = v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Borrow Vendors')),
      body: _items.isEmpty
          ? const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No borrow-vendors yet',
              message: 'These are your material suppliers. Tap + to add one.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final v = _items[i];
                return EntryTile(
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.borrowVendors,
                  title: v.name,
                  subtitle: v.phone,
                  onTap: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => BorrowVendorDetailScreen(borrowVendor: v)));
                    _load();
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    color: AppColors.muted,
                    onPressed: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BorrowVendorFormScreen(borrowVendor: v)));
                      _load();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add supplier'),
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const BorrowVendorFormScreen()));
          _load();
        },
      ),
    );
  }
}
