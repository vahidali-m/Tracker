import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/truck.dart';
import '../../models/vendor.dart';
import '../../models/borrow_vendor.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _month = DateTime.now();

  Map<String, double>? _overall;
  List<Map<String, dynamic>> _truckSummary = [];
  List<Map<String, dynamic>> _vendorSummary = [];
  List<Map<String, dynamic>> _borrowVendorSummary = [];

  String get _monthKey => DateFormat('yyyy-MM').format(_month);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final overall = await DbHelper.instance.monthlyOverallSummary(_monthKey);
    final truckSum = await DbHelper.instance.monthlyTruckSummary(_monthKey);
    final vendorSum = await DbHelper.instance.vendorSummary(month: _monthKey);
    final borrowSum = await DbHelper.instance.borrowVendorSummary(month: _monthKey);
    if (mounted) {
      setState(() {
        _overall = overall;
        _truckSummary = truckSum;
        _vendorSummary = vendorSum
          ..sort((a, b) => (b['totalAmount'] as double)
              .compareTo(a['totalAmount'] as double));
        _borrowVendorSummary = borrowSum
          ..sort((a, b) =>
              (b['totalCost'] as double).compareTo(a['totalCost'] as double));
      });
    }
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reports'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              color: AppColors.bg,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.muted,
                indicatorColor: AppColors.primary,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
                labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                unselectedLabelStyle:
                    TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                tabs: [
                  Tab(text: 'Overview'),
                  Tab(text: 'By Vendor'),
                  Tab(text: 'By Borrow Vendor'),
                ],
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            MonthNavigator(month: _month, onDelta: _changeMonth),
            const SizedBox(height: 4),
            Expanded(
              child: TabBarView(
                children: [
                  _overviewTab(),
                  _vendorTab(),
                  _borrowVendorTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewTab() {
    if (_overall == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final net = _overall!['netEstimate'] ?? 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        AppCard(
          gradient: AppDecor.heroGradient,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Net profit estimate',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.85), fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                appCurrency.format(net),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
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
                    _heroRow('Total trips', '${_overall!['tripCount']!.toInt()}'),
                    _heroRow('Sales revenue',
                        appCurrency.format(_overall!['revenue'])),
                    _heroRow('Borrow cost',
                        appCurrency.format(_overall!['borrowCost'])),
                    _heroRow('Diesel cost',
                        appCurrency.format(_overall!['dieselCost']),
                        last: true),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionLabel('Per-truck breakdown'),
        if (_truckSummary.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child:
                EmptyState(icon: Icons.fire_truck_outlined, title: 'No trucks added yet'),
          ),
        ..._truckSummary.map((s) {
          final truck = s['truck'] as Truck;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconBadge(Icons.fire_truck_outlined,
                          color: AppColors.trucks, size: 18, padding: 8),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(truck.displayName,
                                style: Theme.of(context).textTheme.titleSmall),
                            if (truck.driverName != null)
                              Text('Driver: ${truck.driverName}',
                                  style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  MetricRow('Trips this month', '${s['tripCount']}'),
                  MetricRow('Revenue', appCurrency.format(s['revenue']),
                      valueColor: AppColors.revenue),
                  MetricRow('Diesel cost', appCurrency.format(s['dieselCost']),
                      valueColor: AppColors.expense),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _vendorTab() {
    if (_vendorSummary.isEmpty) {
      return const EmptyState(
          icon: Icons.storefront_outlined, title: 'No vendors / trips yet');
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      itemCount: _vendorSummary.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final s = _vendorSummary[i];
        final vendor = s['vendor'] as Vendor;
        return EntryTile(
          icon: Icons.storefront_outlined,
          color: AppColors.vendors,
          title: vendor.name,
          subtitle: '${s['tripCount']} trips this month',
          amount: appCurrency.format(s['totalAmount']),
          amountColor: AppColors.revenue,
        );
      },
    );
  }

  Widget _borrowVendorTab() {
    if (_borrowVendorSummary.isEmpty) {
      return const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'No borrow-vendors / transactions yet');
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      itemCount: _borrowVendorSummary.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final s = _borrowVendorSummary[i];
        final bv = s['borrowVendor'] as BorrowVendor;
        return EntryTile(
          icon: Icons.inventory_2_outlined,
          color: AppColors.borrowVendors,
          title: bv.name,
          subtitle:
              '${s['txnCount']} transactions · Qty: ${s['totalQuantity']}',
          amount: appCurrency.format(s['totalCost']),
          amountColor: AppColors.expense,
        );
      },
    );
  }

  Widget _heroRow(String label, String value, {bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  TextStyle(color: Colors.white.withOpacity(0.82), fontSize: 13.5)),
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
}
