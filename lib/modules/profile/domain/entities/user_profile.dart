class UserProfile {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl = '',
  });
}
