class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String? avatarUrl;
  final double rating;
  final int totalTrips;
  final int totalKm;
  final String role; // 'passenger', 'driver', 'both'
  final bool isVerified;

  AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.avatarUrl,
    this.rating = 5.0,
    this.totalTrips = 0,
    this.totalKm = 0,
    this.role = 'both',
    this.isVerified = false,
  });

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U';
  }

  AppUser copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    double? rating,
    int? totalTrips,
    int? totalKm,
    String? role,
    bool? isVerified,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      totalKm: totalKm ?? this.totalKm,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
