// Screen 3: Scan and pay. Opens the camera, reads the trip QR code and shows
// the trip, driver and fare before paying.
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../db.dart';
import '../ui.dart';
import 'history_screen.dart';

class ScanPayScreen extends StatefulWidget {
  const ScanPayScreen({super.key});

  @override
  State<ScanPayScreen> createState() => _ScanPayScreenState();
}

class _ScanPayScreenState extends State<ScanPayScreen> {
  final _manual = TextEditingController();
  String? _tripId;
  Map<String, dynamic> _trip = {};
  String _driverName = '';
  bool _busy = false;
  String _lastScan = '';

  Future<void> _load(String raw, {bool fromCamera = false}) async {
    final id = raw.trim();
    // The camera reads the same QR many times a second, so ignore repeats.
    if (_busy || _tripId != null || (fromCamera && id == _lastScan)) return;
    _lastScan = id;
    setState(() => _busy = true);
    try {
      final r = await checkTrip(id);
      if (!mounted) return;
      switch (r.status) {
        case PayStatus.invalid:
          showMessage(context, 'Invalid QR code', 'This trip does not exist. Please scan again.');
          break;
        case PayStatus.closed:
          showMessage(context, 'Trip closed', 'The driver has closed this trip. Payment is not allowed.');
          break;
        case PayStatus.alreadyPaid:
          showMessage(context, 'Already paid', 'You already paid for this trip. You will not be charged again.',
              error: false);
          break;
        default:
          final d = await userRef('${r.trip['driverId']}').child('name').get();
          setState(() {
            _tripId = id;
            _trip = r.trip;
            _driverName = '${d.value ?? '-'}';
          });
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Connection error', 'Could not load the trip. Check your internet and try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pay() async {
    setState(() => _busy = true);
    try {
      final r = await payTrip(_tripId!);
      if (!mounted) return;
      switch (r.status) {
        case PayStatus.ok:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HistoryScreen(
                receipt: Receipt(
                    tripId: _tripId!, trip: _trip, driverName: _driverName, fare: r.fare, balance: r.balance),
              ),
            ),
          );
          break;
        case PayStatus.insufficient:
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              icon: const IconTile(Icons.account_balance_wallet_outlined, fg: kRed, bg: kSoftRed, size: 52),
              title: const Text('Insufficient balance', style: TextStyle(fontWeight: FontWeight.w700, color: kInk)),
              content: Text(
                  'The fare is ${rm(r.fare)} but your balance is ${rm(r.balance)}. No money was deducted.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: kMuted)),
              actions: [
                Row(children: [
                  Expanded(child: SecondaryButton(label: 'Cancel', onPressed: () => Navigator.pop(ctx))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Top up',
                      color: kYellow,
                      foreground: kInk,
                      onPressed: () {
                        Navigator.pop(ctx);
                        showTopUpSheet(context);
                      },
                    ),
                  ),
                ]),
              ],
            ),
          );
          break;
        case PayStatus.closed:
          showMessage(context, 'Trip closed', 'The driver has closed this trip. Payment is not allowed.');
          break;
        case PayStatus.alreadyPaid:
          showMessage(context, 'Already paid', 'You will not be charged again.', error: false);
          break;
        case PayStatus.invalid:
          showMessage(context, 'Invalid trip', 'This trip no longer exists.');
          break;
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Connection error', 'Payment was not completed. No money was deducted. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: minimalBar(_tripId == null ? 'Scan to pay' : 'Confirm payment'),
      body: _tripId == null ? _scanner() : _tripDetails(),
    );
  }

  Widget _scanner() {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(fit: StackFit.expand, children: [
            MobileScanner(
              onDetect: (capture) {
                final value = capture.barcodes.isNotEmpty ? capture.barcodes.first.rawValue : null;
                if (value != null) _load(value, fromCamera: true);
              },
            ),
            // Simple frame in the middle to show where to point the camera.
            Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 3),
                ),
              ),
            ),
            if (_busy) const Center(child: CircularProgressIndicator(color: Colors.white)),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      const Text("Point the camera at the driver's QR code",
          textAlign: TextAlign.center, style: TextStyle(color: kMuted)),
      const Label('No camera? Type the Trip ID'),
      Row(children: [
        Expanded(child: TextField(controller: _manual, decoration: field('Trip ID', icon: Icons.tag))),
        const SizedBox(width: 10),
        SizedBox(
          width: 90,
          child: PrimaryButton(label: 'Load', onPressed: _busy ? null : () => _load(_manual.text)),
        ),
      ]),
    ]);
  }

  Widget _tripDetails() {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const StatusPill('Trip found', fg: kGreen, bg: kSoftGreen),
          const SizedBox(height: 16),
          RouteView(from: '${_trip['from']}', to: '${_trip['to']}'),
          const SizedBox(height: 16),
          const Divider(height: 1, color: kLine),
          const SizedBox(height: 8),
          InfoLine('Date and time', '${_trip['dateTime']}'),
          InfoLine('Driver', _driverName),
          InfoLine('Trip ID', _tripId!),
        ]),
      ),
      const SizedBox(height: 14),
      Panel(
        child: Row(children: [
          const Expanded(child: Text('Fare', style: TextStyle(color: kMuted, fontSize: 15))),
          Text(rm(_trip['fare']),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: kInk)),
        ]),
      ),
      const SizedBox(height: 18),
      PrimaryButton(
        label: _busy ? 'Paying...' : 'Pay with wallet',
        icon: Icons.account_balance_wallet_outlined,
        color: kYellow,
        foreground: kInk,
        onPressed: _busy ? null : _pay,
      ),
      const SizedBox(height: 10),
      const TrackDriverTile(),
    ]);
  }
}
