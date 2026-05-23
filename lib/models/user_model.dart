class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String locationState;
  final List<String> wishlist;

  UserModel({
    required this.uid,
    required this.email,
    this.fullName = '',
    this.phoneNumber = '',
    this.locationState = '',
    this.wishlist = const [],
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? data['displayName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      locationState: data['locationState'] ?? '',
      wishlist: List<String>.from(data['wishlist'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'locationState': locationState,
      'wishlist': wishlist,
    };
  }
}
