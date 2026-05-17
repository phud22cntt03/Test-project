import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trip.dart';

class TripService {
  static final _db = FirebaseFirestore.instance;
  static const _col = 'trips';

  // ─── Stream real-time chuyến đi available ──────────────────────
  static Stream<List<Trip>> watchAvailableTrips() {
    return _db
        .collection(_col)
        .where('status', isEqualTo: 'available')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _fromDoc(d)).toList());
  }

  // ─── Lấy chuyến đi theo ID ──────────────────────────────────────
  static Future<Trip?> getTripById(String id) async {
    final doc = await _db.collection(_col).doc(id).get();
    if (!doc.exists) return null;
    return _fromDoc(doc);
  }

  // ─── Tìm kiếm chuyến đi ─────────────────────────────────────────
  static Future<List<Trip>> searchTrips({
    String? fromQuery,
    String? toQuery,
    String vehicleType = 'all',
    int minSeats = 1,
    String sortBy = 'newest',
  }) async {
    Query<Map<String, dynamic>> query = _db
        .collection(_col)
        .where('status', isEqualTo: 'available')
        .where('availableSeats', isGreaterThanOrEqualTo: minSeats);

    if (vehicleType != 'all') {
      query = query.where('vehicleType', isEqualTo: vehicleType);
    }

    switch (sortBy) {
      case 'price_asc':
        query = query.orderBy('availableSeats').orderBy('pricePerSeat');
        break;
      case 'price_desc':
        query = query.orderBy('availableSeats').orderBy('pricePerSeat', descending: true);
        break;
      case 'rating':
        query = query.orderBy('availableSeats').orderBy('driverRating', descending: true);
        break;
      default: // newest
        query = query.orderBy('availableSeats').orderBy('createdAt', descending: true);
    }

    final snap = await query.limit(50).get();
    var results = snap.docs.map((d) => _fromDoc(d)).toList();

    // Client-side filter cho text search (Firestore không hỗ trợ full-text)
    if (fromQuery != null && fromQuery.isNotEmpty) {
      results = results.where((t) =>
        t.pickupLocation.toLowerCase().contains(fromQuery.toLowerCase())).toList();
    }
    if (toQuery != null && toQuery.isNotEmpty) {
      results = results.where((t) =>
        t.dropoffLocation.toLowerCase().contains(toQuery.toLowerCase())).toList();
    }

    return results;
  }

  // ─── Tạo chuyến đi mới ──────────────────────────────────────────
  static Future<Trip> createTrip(Trip trip, String driverId) async {
    final ref = _db.collection(_col).doc();
    final data = _toMap(trip, driverId);
    data['id'] = ref.id;
    data['createdAt'] = FieldValue.serverTimestamp();
    await ref.set(data);
    return Trip(
      id: ref.id, driverName: trip.driverName,
      driverAvatar: trip.driverAvatar, driverRating: trip.driverRating,
      vehicleName: trip.vehicleName, licensePlate: trip.licensePlate,
      pickupLocation: trip.pickupLocation, dropoffLocation: trip.dropoffLocation,
      pickupTime: trip.pickupTime, dropoffTime: trip.dropoffTime,
      pricePerSeat: trip.pricePerSeat, availableSeats: trip.availableSeats,
      vehicleType: trip.vehicleType, driverNote: trip.driverNote, status: 'available',
    );
  }

  // ─── Lấy chuyến đi của một tài xế ──────────────────────────────
  static Future<List<Trip>> getDriverTrips(String driverId) async {
    final snap = await _db.collection(_col)
        .where('driverId', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => _fromDoc(d)).toList();
  }

  // ─── Hủy chuyến (tài xế) ────────────────────────────────────────
  static Future<void> cancelTrip(String tripId) async {
    await _db.collection(_col).doc(tripId).update({'status': 'cancelled'});
  }

  // ─── Helpers ────────────────────────────────────────────────────
  static Trip _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Trip(
      id: doc.id,
      driverName: d['driverName'] ?? '',
      driverAvatar: d['driverAvatar'] ?? '',
      driverRating: (d['driverRating'] as num?)?.toDouble() ?? 5.0,
      vehicleName: d['vehicleName'] ?? '',
      licensePlate: d['licensePlate'] ?? '',
      pickupLocation: d['pickupLocation'] ?? '',
      dropoffLocation: d['dropoffLocation'] ?? '',
      pickupTime: d['pickupTime'] ?? '',
      dropoffTime: d['dropoffTime'] ?? '',
      pricePerSeat: d['pricePerSeat'] ?? 0,
      availableSeats: d['availableSeats'] ?? 0,
      vehicleType: d['vehicleType'] ?? 'car',
      driverNote: d['driverNote'],
      status: d['status'] ?? 'available',
    );
  }

  static Map<String, dynamic> _toMap(Trip t, String driverId) => {
    'driverId': driverId,
    'driverName': t.driverName,
    'driverAvatar': t.driverAvatar,
    'driverRating': t.driverRating,
    'vehicleName': t.vehicleName,
    'licensePlate': t.licensePlate,
    'vehicleType': t.vehicleType,
    'pickupLocation': t.pickupLocation,
    'dropoffLocation': t.dropoffLocation,
    'pickupTime': t.pickupTime,
    'dropoffTime': t.dropoffTime,
    'pricePerSeat': t.pricePerSeat,
    'totalSeats': t.availableSeats,
    'availableSeats': t.availableSeats,
    'driverNote': t.driverNote,
    'status': 'available',
  };
}
