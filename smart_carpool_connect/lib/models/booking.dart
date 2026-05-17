import 'trip.dart';

class Booking {
  final String id;
  final String tripId;
  final String passengerId;
  final String passengerName;
  final String passengerAvatar;
  final int seatsBooked;
  final int totalPrice;
  final String status; // 'pending', 'confirmed', 'cancelled', 'completed'
  final DateTime createdAt;
  final String? cancelReason;
  final double? passengerRating;
  final double? driverRating;

  Booking({
    required this.id,
    required this.tripId,
    required this.passengerId,
    required this.passengerName,
    this.passengerAvatar = '',
    this.seatsBooked = 1,
    required this.totalPrice,
    this.status = 'pending',
    required this.createdAt,
    this.cancelReason,
    this.passengerRating,
    this.driverRating,
  });

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Chờ xác nhận';
      case 'confirmed': return 'Đã xác nhận';
      case 'cancelled': return 'Đã hủy';
      case 'completed': return 'Hoàn thành';
      default: return status;
    }
  }

  Booking copyWith({String? status, String? cancelReason, double? passengerRating, double? driverRating}) {
    return Booking(
      id: id,
      tripId: tripId,
      passengerId: passengerId,
      passengerName: passengerName,
      passengerAvatar: passengerAvatar,
      seatsBooked: seatsBooked,
      totalPrice: totalPrice,
      status: status ?? this.status,
      createdAt: createdAt,
      cancelReason: cancelReason ?? this.cancelReason,
      passengerRating: passengerRating ?? this.passengerRating,
      driverRating: driverRating ?? this.driverRating,
    );
  }
}

class MyTrip {
  final Trip trip;
  final Booking? booking; // null nếu là tài xế
  final bool isDriver;

  MyTrip({required this.trip, this.booking, this.isDriver = false});
}
