// Screen 6: Driver payment status. Lists passengers as Paid or Unpaid and
// shows the total collected. Updates live when a passenger pays.
import 'package:flutter/material.dart';

import '../db.dart';
import '../ui.dart';

class PaymentStatusScreen extends StatelessWidget {
  final String tripId;
  const PaymentStatusScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: minimalBar('Payment status'),
      body: StreamBuilder(
        stream: tripRef(tripId).onValue,
        builder: (context, snap) {
          final t = asMap(snap.data?.snapshot.value);
          final passengers = asMap(t['passengers']);
          final paidCount = passengers.values.where((p) => asMap(p)['paid'] == true).length;
          final total = paidCount * toMoney(t['fare']);
          return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
            Panel(
              padding: const EdgeInsets.all(22),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total collected', style: TextStyle(color: kMuted)),
                const SizedBox(height: 4),
                Text(rm(total), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: kInk)),
                const SizedBox(height: 14),
                Row(children: [
                  _stat('Paid', '$paidCount / ${t['seats'] ?? '-'}'),
                  const SizedBox(width: 10),
                  _stat('Status', t['status'] == 'open' ? 'Open' : 'Closed'),
                ]),
              ]),
            ),
            const Label('Passengers'),
            if (passengers.isEmpty)
              const Panel(child: EmptyNote('No passengers have scanned yet.'))
            else
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(children: [
                  for (var i = 0; i < passengers.length; i++) ...[
                    if (i > 0) const Divider(height: 1, color: kLine),
                    _passengerRow(passengers.keys.elementAt(i), asMap(passengers.values.elementAt(i))),
                  ],
                ]),
              ),
          ]);
        },
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: kMuted, fontSize: 13)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: kInk)),
        ]),
      ),
    );
  }

  Widget _passengerRow(String uid, Map<String, dynamic> p) {
    final paid = p['paid'] == true;
    return FutureBuilder(
      future: userRef(uid).child('name').get(),
      builder: (context, s) => RowItem(
        leading: const IconTile(Icons.person_outline),
        title: '${s.data?.value ?? '...'}',
        trailing: paid
            ? const StatusPill('Paid', fg: kGreen, bg: kSoftGreen)
            : const StatusPill('Unpaid', fg: kRed, bg: kSoftRed),
      ),
    );
  }
}
