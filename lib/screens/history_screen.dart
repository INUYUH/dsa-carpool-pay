// Screen 4: Receipt and history. Confirms the payment and lists past top-ups
// and payments with the balance after each one.
import 'package:flutter/material.dart';

import '../db.dart';
import '../ui.dart';

class Receipt {
  final String tripId;
  final Map<String, dynamic> trip;
  final String driverName;
  final double fare;
  final double balance;
  const Receipt({
    required this.tripId,
    required this.trip,
    required this.driverName,
    required this.fare,
    required this.balance,
  });
}

class HistoryScreen extends StatelessWidget {
  final Receipt? receipt;
  const HistoryScreen({super.key, this.receipt});

  @override
  Widget build(BuildContext context) {
    final r = receipt;
    return Scaffold(
      appBar: minimalBar(r == null ? 'History' : 'Receipt'),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
        if (r != null) ...[
          Panel(
            padding: const EdgeInsets.all(22),
            child: Column(children: [
              const IconTile(Icons.check_rounded, fg: kGreen, bg: kSoftGreen, size: 60),
              const SizedBox(height: 14),
              const Text('Payment successful', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kInk)),
              const SizedBox(height: 4),
              Text(rm(r.fare), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: kInk)),
              const SizedBox(height: 16),
              const Divider(height: 1, color: kLine),
              const SizedBox(height: 8),
              InfoLine('Route', '${r.trip['from']} → ${r.trip['to']}'),
              InfoLine('Driver', r.driverName),
              InfoLine('Trip ID', r.tripId),
              InfoLine('New balance', rm(r.balance), bold: true),
            ]),
          ),
          const SizedBox(height: 4),
        ],
        const Label('Transactions'),
        StreamBuilder(
          stream: txRef.orderByChild('userId').equalTo(myUid).onValue,
          builder: (context, snap) {
            final list = asMap(snap.data?.snapshot.value).values.map(asMap).toList()
              ..sort((a, b) => toMoney(b['timestamp']).compareTo(toMoney(a['timestamp'])));
            if (list.isEmpty) return const Panel(child: EmptyNote('No transactions yet.'));
            return Panel(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: kLine),
                  _TxRow(list[i]),
                ],
              ]),
            );
          },
        ),
      ]),
    );
  }
}

class _TxRow extends StatelessWidget {
  final Map<String, dynamic> t;
  const _TxRow(this.t);

  @override
  Widget build(BuildContext context) {
    final isTopUp = t['type'] == 'topup';
    return RowItem(
      leading: IconTile(isTopUp ? Icons.south_west_rounded : Icons.north_east_rounded,
          fg: isTopUp ? kGreen : kRed, bg: isTopUp ? kSoftGreen : kSoftRed),
      title: isTopUp ? 'Top up' : 'Fare payment',
      subtitle: '${formatTime(t['timestamp'])} · Balance ${rm(t['balanceAfter'])}',
      trailing: Text('${isTopUp ? '+' : '-'}${rm(t['amount'])}',
          style: TextStyle(fontWeight: FontWeight.w700, color: isTopUp ? kGreen : kInk)),
    );
  }
}
