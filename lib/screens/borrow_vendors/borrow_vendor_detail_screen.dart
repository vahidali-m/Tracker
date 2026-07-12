import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/db_helper.dart';
import '../../models/borrow_vendor.dart';
import '../../models/borrow_transaction.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui.dart';

class BorrowVendorDetailScreen extends StatefulWidget {
  final BorrowVendor borrowVendor;
  const BorrowVendorDetailScreen({super.key, required this.borrowVendor});

  @override
  State<BorrowVendorDetailScreen> createState() =>
      _BorrowVendorDetailScreenState();
}

class _BorrowVendorDetailScreenState extends State<BorrowVendorDetailScreen> {
  List<BorrowTransaction> _txns = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final txns = await DbHelper.instance
        .getBorrowTransactions(borrowVendorId: widget.borrowVendor.id);
    if (mounted) setState(() => _txns = txns);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.borrowVendor;
    final totalCost = _txns.fold<double>(0, (sum, t) => sum + t.cost);
    final totalQty = _txns.fold<double>(0, (sum, t) => sum + (t.quantity ?? 0));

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
                    IconBadge(Icons.inventory_2_outlined,
                        color: AppColors.borrowVendors, size: 24, padding: 12),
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
                  child: _statCard('Transactions', '${_txns.length}',
                      AppColors.borrowVendors)),
              const SizedBox(width: 12),
              Expanded(
                  child: _statCard('Total cost',
                      appCurrency.format(totalCost), AppColors.expense)),
            ],
          ),
          const SizedBox(height: 10),
          _statCard('Total quantity borrowed', '$totalQty', AppColors.trucks,
              wide: true),
          const SizedBox(height: 24),
          const SectionLabel('Borrow history'),
          if (_txns.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: EmptyState(
                  icon: Icons.swap_horiz_rounded,
                  title: 'No borrow transactions yet'),
            ),
          ..._txns.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: EntryTile(
                  icon: Icons.swap_horiz_rounded,
                  color: AppColors.borrowTxn,
                  title: _fmtDate(t.date),
                  subtitle:
                      '${t.material ?? ''}${t.quantity != null ? ' · Qty: ${t.quantity}' : ''}',
                  amount: appCurrency.format(t.cost),
                  amountColor: AppColors.expense,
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

  Widget _statCard(String label, String value, Color color,
          {bool wide = false}) =>
      AppCard(
        padding: const EdgeInsets.all(16),
        child: wide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodyMedium),
                  Text(value,
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: color)),
                ],
              )
            : Column(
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
