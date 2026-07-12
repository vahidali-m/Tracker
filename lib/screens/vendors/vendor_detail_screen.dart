import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/vendor.dart';
import '../../models/trip.dart';
import '../../models/truck.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';

class VendorDetailScreen extends StatefulWidget {
  final Vendor vendor;
  const VendorDetailScreen({super.key, required this.vendor});

  @override
  State<VendorDetailScreen> createState() => _VendorDetailScreenState();
}

class _VendorDetailScreenState extends State<VendorDetailScreen> {
  List<Trip> _trips = [];
  Map<int, Truck> _trucksById = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final trips = await DbHelper.instance.getTrips(vendorId: widget.vendor.id);
    final trucks = await DbHelper.instance.getTrucks();
    if (mounted) {
      setState(() {
        _trips = trips;
        _trucksById = {for (final t in trucks) t.id!: t};
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vendor;
    final totalAmount = _trips.fold<double>(0, (sum, t) => sum + t.amount);

    return Scaffold(
      appBar: AppBar(title: Text(v.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconBadge(Icons.storefront_outlined,
                        color: AppColors.vendors, size: 24, padding: 12),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v.name,
                              style: Theme.of(context).textTheme.titleLarge),
                          if (v.phone != null)
                            Text(v.phone!,
                                style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                if (v.address != null || v.notes != null) const Divider(),
                if (v.address != null) _infoLine(Icons.place_outlined, v.address!),
                if (v.notes != null) _infoLine(Icons.notes_outlined, v.notes!),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _statCard(
                      'Total trips', '${_trips.length}', AppColors.vendors)),
              const SizedBox(width: 12),
              Expanded(
                  child: _statCard('Total billed',
                      appCurrency.format(totalAmount), AppColors.revenue)),
            ],
          ),
          const SizedBox(height: 24),
          const SectionLabel('Trip history'),
          if (_trips.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: EmptyState(
                  icon: Icons.local_shipping_outlined,
                  title: 'No trips recorded yet'),
            ),
          ..._trips.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: EntryTile(
                  icon: Icons.local_shipping_outlined,
                  color: AppColors.trips,
                  title:
                      '${_fmtDate(t.date)} · ${_trucksById[t.truckId]?.displayName ?? 'Truck #${t.truckId}'}',
                  subtitle:
                      '${t.material ?? ''}${t.quantity != null ? ' · Qty: ${t.quantity}' : ''}',
                  amount: appCurrency.format(t.amount),
                  amountColor: AppColors.revenue,
                ),
              )),
        ],
      ),
    );
  }

  Widget _infoLine(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 17, color: AppColors.faint),
            const SizedBox(width: 10),
            Expanded(
                child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
      );

  Widget _statCard(String label, String value, Color color) => AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: -0.4,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
          ],
        ),
      );

  String _fmtDate(String iso) {
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }
}
