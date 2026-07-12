import 'package:flutter/material.dart';
import '../../db/db_helper.dart';
import '../../models/truck.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'truck_form_screen.dart';

class TruckListScreen extends StatefulWidget {
  const TruckListScreen({super.key});

  @override
  State<TruckListScreen> createState() => _TruckListScreenState();
}

class _TruckListScreenState extends State<TruckListScreen> {
  List<Truck> _trucks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await DbHelper.instance.getTrucks();
    if (mounted) setState(() => _trucks = t);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trucks')),
      body: _trucks.isEmpty
          ? const EmptyState(
              icon: Icons.fire_truck_outlined,
              title: 'No trucks yet',
              message: 'Tap + to add your first truck to the fleet.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: _trucks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final t = _trucks[i];
                return EntryTile(
                  icon: Icons.fire_truck_outlined,
                  color: AppColors.trucks,
                  title: t.displayName,
                  subtitle: t.driverName != null ? 'Driver: ${t.driverName}' : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    color: AppColors.muted,
                    onPressed: () async {
                      await Navigator.push(context,
                          MaterialPageRoute(builder: (_) => TruckFormScreen(truck: t)));
                      _load();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add truck'),
        onPressed: () async {
          await Navigator.push(
              context, MaterialPageRoute(builder: (_) => const TruckFormScreen()));
          _load();
        },
      ),
    );
  }
}
