import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/borrow_transaction.dart';
import '../../models/borrow_vendor.dart';
import '../../models/truck.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'borrow_transaction_form_screen.dart';

class BorrowTransactionListScreen extends StatefulWidget {
  const BorrowTransactionListScreen({super.key});

  @override
  State<BorrowTransactionListScreen> createState() =>
      _BorrowTransactionListScreenState();
}

class _BorrowTransactionListScreenState
    extends State<BorrowTransactionListScreen> {
  List<BorrowTransaction> _txns = [];
  Map<int, BorrowVendor> _vendorsById = {};
  Map<int, Truck> _trucksById = {};
  DateTime _month = DateTime.now();

  String get _monthKey => DateFormat('yyyy-MM').format(_month);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final txns = await DbHelper.instance.getBorrowTransactions(month: _monthKey);
    final vendors = await DbHelper.instance.getBorrowVendors();
    final trucks = await DbHelper.instance.getTrucks();
    if (mounted) {
      setState(() {
        _txns = txns;
        _vendorsById = {for (final v in vendors) v.id!: v};
        _trucksById = {for (final t in trucks) t.id!: t};
      });
    }
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final total = _txns.fold<double>(0, (sum, t) => sum + t.cost);
    return Scaffold(
      appBar: AppBar(title: const Text('Borrow Transactions')),
      body: Column(
        children: [
          MonthNavigator(month: _month, onDelta: _changeMonth),
          SummaryStrip(
            count: '${_txns.length} transactions',
            totalLabel: 'Total cost',
            total: appCurrency.format(total),
            totalColor: AppColors.expense,
          ),
          Expanded(
            child: _txns.isEmpty
                ? const EmptyState(
                    icon: Icons.swap_horiz_rounded,
                    title: 'No borrow transactions',
                    message: 'Tap + to record borrowed material.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: _txns.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final t = _txns[i];
                      final truck = t.truckId != null
                          ? ' · ${_trucksById[t.truckId]?.displayName ?? ''}'
                          : '';
                      return EntryTile(
                        icon: Icons.swap_horiz_rounded,
                        color: AppColors.borrowTxn,
                        title: _vendorsById[t.borrowVendorId]?.name ??
                            'Vendor #${t.borrowVendorId}',
                        subtitle:
                            '${_fmtDate(t.date)}${t.material != null ? ' · ${t.material}' : ''}$truck',
                        amount: appCurrency.format(t.cost),
                        amountColor: AppColors.expense,
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      BorrowTransactionFormScreen(txn: t)));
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
        label: const Text('Add borrow'),
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const BorrowTransactionFormScreen()));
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
