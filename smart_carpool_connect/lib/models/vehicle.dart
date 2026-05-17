class Vehicle {
  final String id;
  final String ownerId;
  final String name; // e.g. 'Toyota Vios'
  final String licensePlate;
  final String type; // 'car', 'motorbike'
  final String color;
  final int seats;
  final bool isDefault;

  Vehicle({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.licensePlate,
    this.type = 'car',
    this.color = 'Trắng',
    this.seats = 4,
    this.isDefault = false,
  });

  String get typeLabel => type == 'car' ? 'Ô tô' : 'Xe máy';

  Vehicle copyWith({
    String? name,
    String? licensePlate,
    String? type,
    String? color,
    int? seats,
    bool? isDefault,
  }) {
    return Vehicle(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      licensePlate: licensePlate ?? this.licensePlate,
      type: type ?? this.type,
      color: color ?? this.color,
      seats: seats ?? this.seats,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
