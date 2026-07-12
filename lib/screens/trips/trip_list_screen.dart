import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/trip.dart';
import '../../models/truck.dart';
import '../../models/vendor.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'trip_form_screen.dart';

class TripListScreen extends StatefulWidget {
  const TripListScreen({super.key});

  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  List<Trip> _trips = [];
  Map<int, Truck> _trucksById = {};
  Map<int, Vendor> _vendorsById = {};
  DateTime _month = DateTime.now();

  String get _monthKey => DateFormat('yyyy-MM').format(_month);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final trips = await DbHelper.instance.getTrips(month: _monthKey);
    final trucks = await DbHelper.instance.getTrucks();
    final vendors = await DbHelper.instance.getVendors();
    if (mounted) {
      setState(() {
        _trips = trips;
        _trucksById = {for (final t in trucks) t.id!: t};
        _vendorsById = {for (final v in vendors) v.id!: v};
      });
    }
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final total = _trips.fold<double>(0, (sum, t) => sum + t.amount);
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Trips')),
      body: Column(
        children: [
          MonthNavigator(month: _month, onDelta: _changeMonth),
          SummaryStrip(
            count: '${_trips.length} trips',
            totalLabel: 'Revenue',
            total: appCurrency.format(total),
            totalColor: AppColors.revenue,
          ),
          Expanded(
            child: _trips.isEmpty
                ? const EmptyState(
                    icon: Icons.local_shipping_outlined,
                    title: 'No trips this month',
                    message: 'Tap + to log a sales trip.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: _trips.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final t = _trips[i];
                      final truck = _trucksById[t.truckId]?.displayName ??
                          'Truck #${t.truckId}';
                      return EntryTile(
                        icon: Icons.local_shipping_outlined,
                        color: AppColors.trips,
                        title: _vendorsById[t.vendorId]?.name ??
                            'Vendor #${t.vendorId}',
                        subtitle:
                            '${_fmtDate(t.date)} · $truck${t.material != null ? ' · ${t.material}' : ''}',
                        amount: appCurrency.format(t.amount),
                        amountColor: AppColors.revenue,
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => TripFormScreen(trip: t)));
                          _load();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add trip'),
        onPressed: () async {
          await Navigator.push(
              context, MaterialPageRoute(builder: (_) => const TripFormScreen()));
          _load();
        },
      ),
    );
  }

  String _fmtDate(String iso) {
    try {
      return DateFormat('dd MMM').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }
}
