class Trip {
  final String id;
  final String driverName;
  final String driverAvatar;
  final double driverRating;
  final String vehicleName;
  final String licensePlate;
  final String pickupLocation;
  final String dropoffLocation;
  final String pickupTime;
  final String dropoffTime;
  final int pricePerSeat;
  final int availableSeats;
  final String vehicleType; // 'car' or 'motorbike'
  final String? driverNote;
  final String status; // 'available', 'completed', 'cancelled'

  Trip({
    required this.id,
    required this.driverName,
    this.driverAvatar = '',
    required this.driverRating,
    required this.vehicleName,
    required this.licensePlate,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.pickupTime,
    this.dropoffTime = '',
    required this.pricePerSeat,
    this.availableSeats = 3,
    this.vehicleType = 'car',
    this.driverNote,
    this.status = 'available',
  });
}

class CommunityPost {
  final String id;
  final String authorName;
  final String authorAvatar;
  final String content;
  final String timeAgo;
  final int likes;
  final int comments;

  CommunityPost({
    required this.id,
    required this.authorName,
    this.authorAvatar = '',
    required this.content,
    required this.timeAgo,
    this.likes = 0,
    this.comments = 0,
  });
}
