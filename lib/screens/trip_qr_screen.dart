// Screen 5: Driver trip QR. Shows the trip details and its unique QR code.
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../db.dart';
import '../ui.dart';
import 'payment_status_screen.dart';

class TripQrScreen extends StatelessWidget {
  final String tripId;
  const TripQrScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: minimalBar('Trip QR'),
      body: StreamBuilder(
        stream: tripRef(tripId).onValue,
        builder: (context, snap) {
          final t = asMap(snap.data?.snapshot.value);
          if (t.isEmpty) return const Center(child: CircularProgressIndicator(color: kBlue));
          final open = t['status'] == 'open';
          return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
            Panel(
              padding: const EdgeInsets.all(22),
              child: Column(children: [
                open
                    ? const StatusPill('Open for payment', fg: kGreen, bg: kSoftGreen)
                    : const StatusPill('Trip closed', fg: kMuted, bg: Color(0xFFF1F1EF)),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kLine),
                  ),
                  child: open
                      ? QrImageView(data: tripId, version: QrVersions.auto, size: 230)
                      : const SizedBox(
                          width: 230,
                          height: 230,
                          child: Center(child: Icon(Icons.lock_outline_rounded, color: kMuted, size: 48)),
                        ),
                ),
                const SizedBox(height: 12),
                SelectableText(tripId, style: const TextStyle(color: kMuted, fontSize: 13, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                const Text('Ask passengers to scan this code to pay.',
                    textAlign: TextAlign.center, style: TextStyle(color: kMuted)),
              ]),
            ),
            const SizedBox(height: 14),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                RouteView(from: '${t['from']}', to: '${t['to']}'),
                const SizedBox(height: 14),
                const Divider(height: 1, color: kLine),
                const SizedBox(height: 8),
                InfoLine('Date and time', '${t['dateTime']}'),
                InfoLine('Seats', '${t['seats']}'),
                InfoLine('Fare per passenger', rm(t['fare']), bold: true),
              ]),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'View payment status',
              icon: Icons.people_outline,
              onPressed: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentStatusScreen(tripId: tripId))),
            ),
            if (open) ...[
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Close trip',
                icon: Icons.block,
                foreground: kRed,
                onPressed: () async {
                  await closeTrip(tripId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      behavior: SnackBarBehavior.floating,
                      content: Text('Trip closed. Passengers can no longer pay.'),
                    ));
                  }
                },
              ),
            ],
          ]);
        },
      ),
    );
  }
}
