// All Firebase Realtime Database work is here.
// Structure follows proposal section 7.1:
//   users/{userId}          name, email, phone, role, walletBalance
//   trips/{tripId}          driverId, from, to, dateTime, fare, seats, status
//     passengers/{userId}   paid (true / false)
//   transactions/{txId}     userId, tripId, type, amount, balanceAfter, timestamp
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

final _db = FirebaseDatabase.instance;

String get myUid => FirebaseAuth.instance.currentUser!.uid;
DatabaseReference userRef(String uid) => _db.ref('users/$uid');
DatabaseReference tripRef(String tripId) => _db.ref('trips/$tripId');
DatabaseReference get tripsRef => _db.ref('trips');
DatabaseReference get txRef => _db.ref('transactions');

double toMoney(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
String rm(Object? v) => 'RM ${toMoney(v).toStringAsFixed(2)}';
Map<String, dynamic> asMap(Object? v) =>
    v is Map ? v.map((k, val) => MapEntry('$k', val)) : <String, dynamic>{};

String formatTime(Object? ms) {
  if (ms is! num) return '';
  final d = DateTime.fromMillisecondsSinceEpoch(ms.toInt());
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}

Future<double> getBalance(String uid) async {
  final snap = await userRef(uid).child('walletBalance').get();
  return toMoney(snap.value);
}

/// Simulated top up. No real bank is connected (proposal 9.0 limitation).
Future<double> topUp(double amount) async {
  final newBalance = await getBalance(myUid) + amount;
  await userRef(myUid).child('walletBalance').set(newBalance);
  await txRef.push().set({
    'userId': myUid,
    'tripId': '',
    'type': 'topup',
    'amount': amount,
    'balanceAfter': newBalance,
    'timestamp': ServerValue.timestamp,
  });
  return newBalance;
}

/// Creates a trip and returns its ID. The QR code holds this ID.
Future<String> createTrip({
  required String from,
  required String to,
  required String dateTime,
  required int seats,
  required double fare,
}) async {
  final ref = tripsRef.push();
  await ref.set({
    'driverId': myUid,
    'from': from,
    'to': to,
    'dateTime': dateTime,
    'seats': seats,
    'fare': fare,
    'status': 'open',
    'createdAt': ServerValue.timestamp,
  });
  return ref.key!;
}

enum PayStatus { ok, invalid, closed, alreadyPaid, insufficient }

class PayResult {
  final PayStatus status;
  final double fare;
  final double balance;
  final Map<String, dynamic> trip;
  const PayResult(this.status, {this.fare = 0, this.balance = 0, this.trip = const {}});
}

/// Loads a scanned trip and checks it. If the trip is valid and not paid yet,
/// the passenger is added to the trip as Unpaid so the driver can see them.
Future<PayResult> checkTrip(String tripId) async {
  if (tripId.isEmpty || tripId.contains(RegExp(r'[.#$\[\]/]'))) {
    return const PayResult(PayStatus.invalid);
  }
  final snap = await tripRef(tripId).get();
  if (!snap.exists) return const PayResult(PayStatus.invalid);
  final trip = asMap(snap.value);
  final fare = toMoney(trip['fare']);
  if (trip['status'] == 'closed') return PayResult(PayStatus.closed, fare: fare, trip: trip);
  final me = asMap(asMap(trip['passengers'])[myUid]);
  if (me['paid'] == true) return PayResult(PayStatus.alreadyPaid, fare: fare, trip: trip);
  if (me.isEmpty) {
    await tripRef(tripId).child('passengers/$myUid').set({'paid': false});
  }
  return PayResult(PayStatus.ok, fare: fare, trip: trip);
}

/// Workflow steps 5 to 9 in proposal section 4.0.
Future<PayResult> payTrip(String tripId) async {
  // Check again just before paying (trip may be closed or already paid).
  final check = await checkTrip(tripId);
  if (check.status != PayStatus.ok) return check;

  final fare = check.fare;
  final balance = await getBalance(myUid);
  if (balance < fare) {
    return PayResult(PayStatus.insufficient, fare: fare, balance: balance, trip: check.trip);
  }

  final newBalance = balance - fare;
  await userRef(myUid).child('walletBalance').set(newBalance);
  await tripRef(tripId).child('passengers/$myUid').set({
    'paid': true,
    'paidAt': ServerValue.timestamp,
  });
  // Driver's earnings increase.
  await userRef('${check.trip['driverId']}')
      .child('walletBalance')
      .set(ServerValue.increment(fare));
  await txRef.push().set({
    'userId': myUid,
    'tripId': tripId,
    'type': 'payment',
    'amount': fare,
    'balanceAfter': newBalance,
    'timestamp': ServerValue.timestamp,
  });
  return PayResult(PayStatus.ok, fare: fare, balance: newBalance, trip: check.trip);
}

Future<void> closeTrip(String tripId) => tripRef(tripId).child('status').set('closed');
