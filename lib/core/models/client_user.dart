class ClientUser {
  const ClientUser({
    required this.id,
    required this.name,
    required this.city,
    required this.email,
  });

  final String id;
  final String name;
  final String city;
  final String email;

  ClientUser copyWith({String? id, String? name, String? city, String? email}) =>
      ClientUser(
        id: id ?? this.id,
        name: name ?? this.name,
        city: city ?? this.city,
        email: email ?? this.email,
      );
}
