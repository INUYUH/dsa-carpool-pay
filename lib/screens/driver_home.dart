// Driver home: earnings, create a trip and the list of my trips.
import 'package:flutter/material.dart';

import '../db.dart';
import '../ui.dart';
import 'trip_qr_screen.dart';

class DriverHome extends StatefulWidget {
  const DriverHome({super.key});

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _time = TextEditingController();
  final _seats = TextEditingController();
  final _fare = TextEditingController();
  bool _busy = false;

  Future<void> _create() async {
    final seats = int.tryParse(_seats.text.trim());
    final fare = double.tryParse(_fare.text.trim());
    if (_from.text.trim().isEmpty || _to.text.trim().isEmpty || _time.text.trim().isEmpty) {
      showMessage(context, 'Missing details', 'Please fill in pickup, destination and time.');
      return;
    }
    if (seats == null || seats <= 0 || fare == null || fare <= 0) {
      showMessage(context, 'Check seats and fare', 'Seats and fare must be numbers more than 0.');
      return;
    }
    setState(() => _busy = true);
    try {
      final id = await createTrip(
          from: _from.text.trim(), to: _to.text.trim(), dateTime: _time.text.trim(), seats: seats, fare: fare);
      for (final c in [_from, _to, _time, _seats, _fare]) {
        c.clear();
      }
      if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => TripQrScreen(tripId: id)));
    } catch (e) {
      if (mounted) showMessage(context, 'Connection error', 'Trip was not created. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder(
          stream: userRef(myUid).onValue,
          builder: (context, snap) {
            final u = asMap(snap.data?.snapshot.value);
            return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 32), children: [
              HomeHeader(name: '${u['name'] ?? ''}', role: 'Driver'),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: kInk, borderRadius: BorderRadius.circular(24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Earnings', style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 14)),
                  const SizedBox(height: 6),
                  Text(rm(u['walletBalance']),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  const SizedBox(height: 4),
                  const Text('Fares paid by passengers through the app',
                      style: TextStyle(color: Color(0x99FFFFFF), fontSize: 13)),
                ]),
              ),
              const Label('Create a trip'),
              Panel(
                child: Column(children: [
                  TextField(controller: _from, decoration: field('Pickup', icon: Icons.trip_origin)),
                  const SizedBox(height: 10),
                  TextField(controller: _to, decoration: field('Destination', icon: Icons.place_outlined)),
                  const SizedBox(height: 10),
                  TextField(
                      controller: _time, decoration: field('Date and time', icon: Icons.schedule_outlined)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: TextField(
                          controller: _seats,
                          keyboardType: TextInputType.number,
                          decoration: field('Seats', icon: Icons.event_seat_outlined)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                          controller: _fare,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: field('Fare (RM)', icon: Icons.payments_outlined)),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: _busy ? 'Creating...' : 'Create trip and show QR',
                    icon: Icons.qr_code_2_rounded,
                    onPressed: _busy ? null : _create,
                  ),
                ]),
              ),
              const Label('My trips'),
              const _MyTrips(),
            ]);
          },
        ),
      ),
    );
  }
}

class _MyTrips extends StatelessWidget {
  const _MyTrips();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: tripsRef.orderByChild('driverId').equalTo(myUid).onValue,
      builder: (context, snap) {
        final trips = asMap(snap.data?.snapshot.value).entries.toList()
          ..sort((a, b) => toMoney(asMap(b.value)['createdAt']).compareTo(toMoney(asMap(a.value)['createdAt'])));
        if (trips.isEmpty) return const Panel(child: EmptyNote('No trips yet.'));
        return Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            for (var i = 0; i < trips.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: kLine),
              _tripRow(context, trips[i].key, asMap(trips[i].value)),
            ],
          ]),
        );
      },
    );
  }

  Widget _tripRow(BuildContext context, String id, Map<String, dynamic> t) {
    final open = t['status'] == 'open';
    return RowItem(
      leading: IconTile(Icons.directions_car_outlined,
          fg: open ? kBlue : kMuted, bg: open ? kSoftBlue : const Color(0xFFF1F1EF)),
      title: '${t['from']} → ${t['to']}',
      subtitle: '${t['dateTime']} · ${rm(t['fare'])}',
      trailing: open ? const StatusPill('Open', fg: kGreen, bg: kSoftGreen) : const StatusPill('Closed', fg: kMuted, bg: Color(0xFFF1F1EF)),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TripQrScreen(tripId: id))),
    );
  }
}
