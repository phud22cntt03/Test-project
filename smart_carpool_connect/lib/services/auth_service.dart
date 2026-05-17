import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream theo dõi trạng thái auth
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static User? get currentFirebaseUser => _auth.currentUser;

  // ─── Đăng ký ────────────────────────────────────────────────────
  static Future<AppUser?> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    // Tạo tài khoản Firebase Auth
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;

    // Cập nhật displayName
    await cred.user!.updateDisplayName(fullName);

    // Tạo document trong Firestore
    final appUser = AppUser(
      id: uid,
      fullName: fullName,
      email: email,
      phone: phone,
      rating: 5.0,
      totalTrips: 0,
      totalKm: 0,
      role: 'both',
      isVerified: false,
    );

    await _db.collection('users').doc(uid).set(_userToMap(appUser));
    return appUser;
  }

  // ─── Đăng nhập ──────────────────────────────────────────────────
  static Future<AppUser?> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _fetchUser(cred.user!.uid);
  }

  // ─── Đăng xuất ──────────────────────────────────────────────────
  static Future<void> logout() => _auth.signOut();

  // ─── Quên mật khẩu ──────────────────────────────────────────────
  static Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  // ─── Lấy thông tin user từ Firestore ────────────────────────────
  static Future<AppUser?> _fetchUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return _mapToUser(doc.id, doc.data()!);
  }

  static Future<AppUser?> getCurrentUserProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _fetchUser(uid);
  }

  // ─── Cập nhật profile ───────────────────────────────────────────
  static Future<void> updateProfile(AppUser user) async {
    await _db.collection('users').doc(user.id).update({
      'fullName': user.fullName,
      'phone': user.phone,
      'avatarUrl': user.avatarUrl,
    });
    await _auth.currentUser?.updateDisplayName(user.fullName);
  }

  // ─── Helpers ────────────────────────────────────────────────────
  static Map<String, dynamic> _userToMap(AppUser u) => {
    'id': u.id,
    'fullName': u.fullName,
    'email': u.email,
    'phone': u.phone,
    'avatarUrl': u.avatarUrl,
    'rating': u.rating,
    'totalTrips': u.totalTrips,
    'totalKm': u.totalKm,
    'role': u.role,
    'isVerified': u.isVerified,
    'createdAt': FieldValue.serverTimestamp(),
  };

  static AppUser _mapToUser(String id, Map<String, dynamic> d) => AppUser(
    id: id,
    fullName: d['fullName'] ?? '',
    email: d['email'] ?? '',
    phone: d['phone'] ?? '',
    avatarUrl: d['avatarUrl'],
    rating: (d['rating'] as num?)?.toDouble() ?? 5.0,
    totalTrips: d['totalTrips'] ?? 0,
    totalKm: d['totalKm'] ?? 0,
    role: d['role'] ?? 'both',
    isVerified: d['isVerified'] ?? false,
  );
}
