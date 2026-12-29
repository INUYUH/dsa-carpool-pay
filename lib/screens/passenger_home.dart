// Screen 2: Passenger home. Wallet balance, Top up, Scan to pay and the list
// of open trips.
import 'package:flutter/material.dart';

import '../db.dart';
import '../ui.dart';
import 'history_screen.dart';
import 'scan_pay_screen.dart';

class PassengerHome extends StatelessWidget {
  const PassengerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder(
          stream: userRef(myUid).onValue,
          builder: (context, snap) {
            final u = asMap(snap.data?.snapshot.value);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                HomeHeader(name: '${u['name'] ?? ''}', role: 'Passenger'),
                const SizedBox(height: 20),
                _BalanceCard(balance: u['walletBalance']),
                const SizedBox(height: 14),
                Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: RowItem(
                    leading: const IconTile(Icons.qr_code_scanner_rounded, fg: Colors.white, bg: kBlue),
                    title: 'Scan trip QR',
                    subtitle: 'Pay your driver from your wallet',
                    trailing: const Icon(Icons.chevron_right_rounded, color: kMuted),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanPayScreen())),
                  ),
                ),
                const SizedBox(height: 10),
                const TrackDriverTile(),
                const Label('Available trips'),
                const _OpenTrips(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final Object? balance;
  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: kBlue, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Wallet balance', style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 14)),
        const SizedBox(height: 6),
        Text(rm(balance),
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => showTopUpSheet(context),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Top up'),
              style: FilledButton.styleFrom(
                backgroundColor: kYellow,
                foregroundColor: kInk,
                minimumSize: const Size.fromHeight(46),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
              icon: const Icon(Icons.receipt_long_outlined, size: 20),
              label: const Text('History'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0x26FFFFFF),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(46),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _OpenTrips extends StatelessWidget {
  const _OpenTrips();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: tripsRef.orderByChild('status').equalTo('open').onValue,
      builder: (context, snap) {
        final trips = asMap(snap.data?.snapshot.value);
        if (trips.isEmpty) return const Panel(child: EmptyNote('No open trips right now.'));
        final rows = trips.values.map(asMap).toList();
        return Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: kLine),
              RowItem(
                leading: const IconTile(Icons.directions_car_outlined),
                title: '${rows[i]['from']} → ${rows[i]['to']}',
                subtitle: '${rows[i]['dateTime']} · ${rows[i]['seats']} seats',
                trailing: Text(rm(rows[i]['fare']),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: kInk)),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text("Scan the driver's QR code to pay for this trip."),
                )),
              ),
            ],
          ]),
        );
      },
    );
  }
}
