import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';

class BookingService {
  static final _db = FirebaseFirestore.instance;
  static const _bookingsCol = 'bookings';
  static const _tripsCol = 'trips';

  // ─── Đặt chỗ (có Transaction để tránh race condition) ─────────────
  static Future<Booking> bookTrip({
    required String tripId,
    required String passengerId,
    required String passengerName,
    required String passengerAvatar,
    required int seatsBooked,
    required int pricePerSeat,
  }) async {
    late Booking booking;

    await _db.runTransaction((tx) async {
      final tripRef = _db.collection(_tripsCol).doc(tripId);
      final tripSnap = await tx.get(tripRef);

      if (!tripSnap.exists) throw Exception('Chuyến đi không tồn tại');

      final available = tripSnap['availableSeats'] as int;
      if (available < seatsBooked) {
        throw Exception('Không đủ ghế trống (còn $available ghế)');
      }

      // Tạo booking
      final bookingRef = _db.collection(_bookingsCol).doc();
      booking = Booking(
        id: bookingRef.id,
        tripId: tripId,
        passengerId: passengerId,
        passengerName: passengerName,
        passengerAvatar: passengerAvatar,
        seatsBooked: seatsBooked,
        totalPrice: seatsBooked * pricePerSeat,
        status: 'confirmed',
        createdAt: DateTime.now(),
      );

      tx.set(bookingRef, {
        'id': bookingRef.id,
        'tripId': tripId,
        'passengerId': passengerId,
        'passengerName': passengerName,
        'passengerAvatar': passengerAvatar,
        'seatsBooked': seatsBooked,
        'totalPrice': seatsBooked * pricePerSeat,
        'status': 'confirmed',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Cập nhật số ghế còn lại (và status nếu hết ghế)
      final newAvailable = available - seatsBooked;
      tx.update(tripRef, {
        'availableSeats': newAvailable,
        'status': newAvailable == 0 ? 'full' : 'available',
      });
    });

    return booking;
  }

  // ─── Hủy đặt chỗ ────────────────────────────────────────────────
  static Future<void> cancelBooking({
    required String bookingId,
    required String tripId,
    required int seatsToRestore,
    required String reason,
  }) async {
    await _db.runTransaction((tx) async {
      final bookingRef = _db.collection(_bookingsCol).doc(bookingId);
      final tripRef = _db.collection(_tripsCol).doc(tripId);

      final tripSnap = await tx.get(tripRef);
      if (tripSnap.exists) {
        final currentAvailable = (tripSnap['availableSeats'] as int?) ?? 0;
        tx.update(tripRef, {
          'availableSeats': currentAvailable + seatsToRestore,
          'status': 'available',
        });
      }

      tx.update(bookingRef, {
        'status': 'cancelled',
        'cancelReason': reason,
        'cancelledAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // ─── Stream danh sách booking của passenger ──────────────────────
  static Stream<List<Booking>> watchMyBookings(String passengerId) {
    return _db
        .collection(_bookingsCol)
        .where('passengerId', isEqualTo: passengerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _fromDoc(d)).toList());
  }

  // ─── Lấy bookings của một chuyến đi (cho tài xế) ────────────────
  static Future<List<Booking>> getBookingsForTrip(String tripId) async {
    final snap = await _db
        .collection(_bookingsCol)
        .where('tripId', isEqualTo: tripId)
        .get();
    return snap.docs.map((d) => _fromDoc(d)).toList();
  }

  // ─── Đánh giá sau chuyến ────────────────────────────────────────
  static Future<void> rateTrip({
    required String bookingId,
    required double passengerRating,
    String? comment,
  }) async {
    await _db.collection(_bookingsCol).doc(bookingId).update({
      'passengerRating': passengerRating,
      'ratingComment': comment,
      'ratedAt': FieldValue.serverTimestamp(),
      'status': 'completed',
    });
  }

  // ─── Helper ─────────────────────────────────────────────────────
  static Booking _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Booking(
      id: doc.id,
      tripId: d['tripId'] ?? '',
      passengerId: d['passengerId'] ?? '',
      passengerName: d['passengerName'] ?? '',
      passengerAvatar: d['passengerAvatar'] ?? '',
      seatsBooked: d['seatsBooked'] ?? 1,
      totalPrice: d['totalPrice'] ?? 0,
      status: d['status'] ?? 'pending',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      cancelReason: d['cancelReason'],
      passengerRating: (d['passengerRating'] as num?)?.toDouble(),
    );
  }
}
