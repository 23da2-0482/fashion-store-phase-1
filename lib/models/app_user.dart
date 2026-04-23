class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String address;

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? address,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}
