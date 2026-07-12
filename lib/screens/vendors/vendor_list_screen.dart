import 'package:flutter/material.dart';
import '../../db/db_helper.dart';
import '../../models/vendor.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'vendor_form_screen.dart';
import 'vendor_detail_screen.dart';

class VendorListScreen extends StatefulWidget {
  const VendorListScreen({super.key});

  @override
  State<VendorListScreen> createState() => _VendorListScreenState();
}

class _VendorListScreenState extends State<VendorListScreen> {
  List<Vendor> _vendors = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await DbHelper.instance.getVendors();
    if (mounted) setState(() => _vendors = v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vendors')),
      body: _vendors.isEmpty
          ? const EmptyState(
              icon: Icons.storefront_outlined,
              title: 'No vendors yet',
              message: 'Vendors are your customers. Tap + to add one.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: _vendors.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final v = _vendors[i];
                return EntryTile(
                  icon: Icons.storefront_outlined,
                  color: AppColors.vendors,
                  title: v.name,
                  subtitle: v.phone,
                  onTap: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => VendorDetailScreen(vendor: v)));
                    _load();
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    color: AppColors.muted,
                    onPressed: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => VendorFormScreen(vendor: v)));
                      _load();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add vendor'),
        onPressed: () async {
          await Navigator.push(
              context, MaterialPageRoute(builder: (_) => const VendorFormScreen()));
          _load();
        },
      ),
    );
  }
}
