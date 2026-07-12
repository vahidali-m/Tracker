import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../db/db_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'vendors/vendor_list_screen.dart';
import 'borrow_vendors/borrow_vendor_list_screen.dart';
import 'trucks/truck_list_screen.dart';
import 'trips/trip_list_screen.dart';
import 'borrow_transactions/borrow_transaction_list_screen.dart';
import 'diesel/diesel_list_screen.dart';
import 'reports/reports_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, double>? _summary;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final month = DateFormat('yyyy-MM').format(DateTime.now());
    final s = await DbHelper.instance.monthlyOverallSummary(month);
    if (mounted) setState(() => _summary = s);
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        titleSpacing: 20,
      ),
      body: RefreshIndicator(
        onRefresh: _loadSummary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _heroCard(monthLabel),
            const SizedBox(height: 24),
            const SectionLabel('Manage'),
            _menuGrid(),
          ],
        ),
      ),
    );
  }

  Widget _heroCard(String monthLabel) {
    return AppCard(
      gradient: AppDecor.heroGradient,
      padding: const EdgeInsets.all(20),
      child: _summary == null
          ? const SizedBox(
              height: 150,
              child: Center(
                  child: CircularProgressIndicator(color: Colors.white70)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.insights_rounded,
                        color: Colors.white70, size: 18),
                    const SizedBox(width: 8),
                    Text('THIS MONTH · ${monthLabel.toUpperCase()}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        )),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Net estimate',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.85), fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  appCurrency.format(_summary!['netEstimate']),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _heroRow('Trips', '${_summary!['tripCount']!.toInt()}'),
                      _heroRow('Revenue', appCurrency.format(_summary!['revenue'])),
                      _heroRow(
                          'Borrow cost', appCurrency.format(_summary!['borrowCost'])),
                      _heroRow('Diesel cost',
                          appCurrency.format(_summary!['dieselCost']),
                          last: true),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _heroRow(String label, String value, {bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: Colors.white.withOpacity(0.82), fontSize: 13.5)),
          Text(value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              )),
        ],
      ),
    );
  }

  Widget _menuGrid() {
    final items = <_MenuItem>[
      _MenuItem(Icons.local_shipping_outlined, 'Trips', 'Sales & billing',
          AppColors.trips, () => const TripListScreen()),
      _MenuItem(Icons.swap_horiz_rounded, 'Borrow', 'Material in',
          AppColors.borrowTxn, () => const BorrowTransactionListScreen()),
      _MenuItem(Icons.local_gas_station_outlined, 'Diesel', 'Fuel expenses',
          AppColors.diesel, () => const DieselListScreen()),
      _MenuItem(Icons.bar_chart_rounded, 'Reports', 'Monthly insights',
          AppColors.reports, () => const ReportsScreen()),
      _MenuItem(Icons.storefront_outlined, 'Vendors', 'Customers',
          AppColors.vendors, () => const VendorListScreen()),
      _MenuItem(Icons.inventory_2_outlined, 'Borrow Vendors', 'Suppliers',
          AppColors.borrowVendors, () => const BorrowVendorListScreen()),
      _MenuItem(Icons.fire_truck_outlined, 'Trucks', 'Fleet',
          AppColors.trucks, () => const TruckListScreen()),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: items.map(_menuCard).toList(),
    );
  }

  Widget _menuCard(_MenuItem item) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () async {
        await Navigator.push(
            context, MaterialPageRoute(builder: (_) => item.builder()));
        _loadSummary();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconBadge(item.icon, color: item.color, size: 22),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 1),
              Text(item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Widget Function() builder;
  _MenuItem(this.icon, this.label, this.subtitle, this.color, this.builder);
}
