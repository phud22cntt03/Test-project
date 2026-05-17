import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/mock_data.dart';

/// Nạp dữ liệu mẫu vào Firestore lần đầu tiên.
/// Chỉ chạy 1 lần — kiểm tra trước khi ghi.
class FirestoreSeeder {
  static final _db = FirebaseFirestore.instance;

  /// Kiểm tra xem Firestore đã có dữ liệu chưa
  static Future<bool> hasData() async {
    final snap = await _db.collection('trips').limit(1).get();
    return snap.docs.isNotEmpty;
  }

  /// Nạp toàn bộ mock data vào Firestore
  static Future<void> seedAll() async {
    final alreadySeeded = await hasData();
    if (alreadySeeded) return; // Không ghi đè

    await _seedTrips();
    await _seedCommunityPosts();
  }

  static Future<void> _seedTrips() async {
    final batch = _db.batch();
    for (final trip in MockData.recentTrips) {
      final ref = _db.collection('trips').doc(trip.id);
      batch.set(ref, {
        'id': trip.id,
        'driverId': 'seed_driver_${trip.id}',
        'driverName': trip.driverName,
        'driverAvatar': trip.driverAvatar,
        'driverRating': trip.driverRating,
        'vehicleName': trip.vehicleName,
        'licensePlate': trip.licensePlate,
        'vehicleType': trip.vehicleType,
        'pickupLocation': trip.pickupLocation,
        'dropoffLocation': trip.dropoffLocation,
        'pickupTime': trip.pickupTime,
        'dropoffTime': trip.dropoffTime,
        'pricePerSeat': trip.pricePerSeat,
        'totalSeats': trip.availableSeats,
        'availableSeats': trip.availableSeats,
        'driverNote': trip.driverNote,
        'status': trip.status,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  static Future<void> _seedCommunityPosts() async {
    final batch = _db.batch();
    for (final post in MockData.communityPosts) {
      final ref = _db.collection('community_posts').doc(post.id);
      batch.set(ref, {
        'id': post.id,
        'authorId': 'seed_author_${post.id}',
        'authorName': post.authorName,
        'authorAvatar': post.authorAvatar,
        'content': post.content,
        'topic': 'all',
        'likes': post.likes,
        'comments': post.comments,
        'likedBy': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
