import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/diesel_expense.dart';
import '../../models/truck.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';
import 'diesel_form_screen.dart';

class DieselListScreen extends StatefulWidget {
  const DieselListScreen({super.key});

  @override
  State<DieselListScreen> createState() => _DieselListScreenState();
}

class _DieselListScreenState extends State<DieselListScreen> {
  List<DieselExpense> _expenses = [];
  Map<int, Truck> _trucksById = {};
  DateTime _month = DateTime.now();

  String get _monthKey => DateFormat('yyyy-MM').format(_month);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final expenses = await DbHelper.instance.getDieselExpenses(month: _monthKey);
    final trucks = await DbHelper.instance.getTrucks();
    if (mounted) {
      setState(() {
        _expenses = expenses;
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
    final total = _expenses.fold<double>(0, (sum, e) => sum + e.cost);
    return Scaffold(
      appBar: AppBar(title: const Text('Diesel Expenses')),
      body: Column(
        children: [
          MonthNavigator(month: _month, onDelta: _changeMonth),
          SummaryStrip(
            count: '${_expenses.length} entries',
            totalLabel: 'Total',
            total: appCurrency.format(total),
            totalColor: AppColors.expense,
          ),
          Expanded(
            child: _expenses.isEmpty
                ? const EmptyState(
                    icon: Icons.local_gas_station_outlined,
                    title: 'No diesel entries',
                    message: 'Tap + to log a fuel expense.')
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: _expenses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final e = _expenses[i];
                      return EntryTile(
                        icon: Icons.local_gas_station_outlined,
                        color: AppColors.diesel,
                        title: _trucksById[e.truckId]?.displayName ??
                            'Truck #${e.truckId}',
                        subtitle:
                            '${_fmtDate(e.date)}${e.liters != null ? ' · ${e.liters} L' : ''}',
                        amount: appCurrency.format(e.cost),
                        amountColor: AppColors.expense,
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => DieselFormScreen(expense: e)));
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
        label: const Text('Add diesel'),
        onPressed: () async {
          await Navigator.push(
              context, MaterialPageRoute(builder: (_) => const DieselFormScreen()));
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
