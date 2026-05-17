# Firebase Flutter Integration Skill

## Mục đích
Skill này hướng dẫn tích hợp Firebase vào dự án Flutter (Smart Carpool Connect) theo kiến trúc chuẩn, có thể tái sử dụng cho các dự án Flutter + Firebase khác.

---

## Stack
- **Firebase Auth** — Xác thực người dùng (email/password, Google)
- **Cloud Firestore** — NoSQL database chính
- **Firebase Storage** — Lưu ảnh avatar, ảnh xe
- **Firebase Messaging** — Push notifications
- **FlutterFire CLI** — Cấu hình tự động

---

## Cấu trúc Firestore Collections

### `users/{userId}`
```json
{
  "id": "string",
  "fullName": "string",
  "email": "string",
  "phone": "string",
  "avatarUrl": "string?",
  "rating": "number",
  "totalTrips": "number",
  "totalKm": "number",
  "role": "passenger | driver | both",
  "isVerified": "boolean",
  "createdAt": "timestamp",
  "fcmToken": "string?"
}
```

### `trips/{tripId}`
```json
{
  "id": "string",
  "driverId": "string",
  "driverName": "string",
  "driverAvatar": "string?",
  "driverRating": "number",
  "vehicleName": "string",
  "licensePlate": "string",
  "vehicleType": "car | motorbike",
  "pickupLocation": "string",
  "pickupLat": "number?",
  "pickupLng": "number?",
  "dropoffLocation": "string",
  "dropoffLat": "number?",
  "dropoffLng": "number?",
  "pickupTime": "string",
  "dropoffTime": "string?",
  "pricePerSeat": "number",
  "totalSeats": "number",
  "availableSeats": "number",
  "driverNote": "string?",
  "status": "available | full | completed | cancelled",
  "createdAt": "timestamp",
  "tripDate": "timestamp"
}
```

### `bookings/{bookingId}`
```json
{
  "id": "string",
  "tripId": "string",
  "passengerId": "string",
  "passengerName": "string",
  "passengerAvatar": "string?",
  "seatsBooked": "number",
  "totalPrice": "number",
  "status": "pending | confirmed | cancelled | completed",
  "createdAt": "timestamp",
  "cancelReason": "string?",
  "passengerRating": "number?",
  "driverRating": "number?"
}
```

### `community_posts/{postId}`
```json
{
  "id": "string",
  "authorId": "string",
  "authorName": "string",
  "authorAvatar": "string?",
  "content": "string",
  "topic": "all | share | qa | tips",
  "likes": "number",
  "comments": "number",
  "likedBy": ["userId1", "userId2"],
  "createdAt": "timestamp"
}
```

### `community_posts/{postId}/comments/{commentId}`
```json
{
  "id": "string",
  "authorId": "string",
  "authorName": "string",
  "content": "string",
  "createdAt": "timestamp"
}
```

---

## Dependencies (pubspec.yaml)

```yaml
dependencies:
  firebase_core: ^3.13.0
  firebase_auth: ^5.5.0
  cloud_firestore: ^5.6.5
  firebase_storage: ^12.4.4
  firebase_messaging: ^15.2.5
  google_sign_in: ^6.2.2
```

---

## Kiến trúc Services

```
lib/
├── services/
│   ├── firebase_service.dart     # Init + base config
│   ├── auth_service.dart         # FirebaseAuth logic
│   ├── firestore_service.dart    # Generic CRUD helper
│   ├── trip_service.dart         # Trip-specific queries
│   ├── booking_service.dart      # Booking logic
│   └── community_service.dart    # Posts + comments
├── providers/ (cập nhật để dùng services)
│   ├── auth_provider.dart
│   ├── trip_provider.dart
│   └── community_provider.dart
```

---

## Firestore Security Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users: chỉ đọc public, chỉ tự chỉnh sửa
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }

    // Trips: đọc public (auth), tạo/sửa nếu là driver
    match /trips/{tripId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth.uid == resource.data.driverId;
      allow delete: if request.auth.uid == resource.data.driverId;
    }

    // Bookings: đọc nếu là passenger hoặc driver của trip
    match /bookings/{bookingId} {
      allow read: if request.auth.uid == resource.data.passengerId;
      allow create: if request.auth != null;
      allow update: if request.auth.uid == resource.data.passengerId;
    }

    // Community posts: đọc public, viết nếu đã auth
    match /community_posts/{postId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth.uid == resource.data.authorId;
      allow delete: if request.auth.uid == resource.data.authorId;

      match /comments/{commentId} {
        allow read: if request.auth != null;
        allow create: if request.auth != null;
        allow delete: if request.auth.uid == resource.data.authorId;
      }
    }
  }
}
```

---

## Checklist tích hợp

### Bước 1: Tạo project Firebase
- [ ] Tạo project tại console.firebase.google.com
- [ ] Thêm Android app (package: `com.example.smart_carpool_connect`)
- [ ] Thêm iOS app (bundle: `com.example.smartCarpoolConnect`)
- [ ] Download `google-services.json` → `android/app/`
- [ ] Download `GoogleService-Info.plist` → `ios/Runner/`

### Bước 2: Cài dependencies
```bash
flutter pub add firebase_core firebase_auth cloud_firestore firebase_storage
flutterfire configure
```

### Bước 3: Cấu hình Android
File `android/build.gradle` — thêm Google Services plugin:
```gradle
buildscript {
  dependencies {
    classpath 'com.google.gms:google-services:4.4.2'
  }
}
```
File `android/app/build.gradle` — thêm:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### Bước 4: Init Firebase trong main.dart
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SmartCarpoolApp());
}
```

### Bước 5: Deploy Security Rules
```bash
firebase deploy --only firestore:rules
```

---

## Patterns chuẩn

### Real-time stream cho trips
```dart
Stream<List<Trip>> watchAvailableTrips() {
  return FirebaseFirestore.instance
    .collection('trips')
    .where('status', isEqualTo: 'available')
    .where('tripDate', isGreaterThan: Timestamp.now())
    .orderBy('tripDate')
    .snapshots()
    .map((snap) => snap.docs.map((d) => Trip.fromMap(d.data())).toList());
}
```

### Atomic booking (Transaction)
```dart
Future<void> bookTrip(String tripId, String userId, int seats) async {
  await FirebaseFirestore.instance.runTransaction((tx) async {
    final tripRef = FirebaseFirestore.instance.collection('trips').doc(tripId);
    final snap = await tx.get(tripRef);
    final available = snap['availableSeats'] as int;
    if (available < seats) throw Exception('Không đủ ghế');
    tx.update(tripRef, {'availableSeats': available - seats});
    tx.set(
      FirebaseFirestore.instance.collection('bookings').doc(),
      { /* booking data */ },
    );
  });
}
```

---

## Notes
- Luôn dùng **Firestore Transactions** cho booking để tránh race condition
- Dùng **StreamBuilder** ở UI thay vì FutureBuilder cho real-time data
- Cache offline: Firestore tự động hỗ trợ offline persistence
- Index: tạo composite index cho queries phức tạp (location + date + status)
