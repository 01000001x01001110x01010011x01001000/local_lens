import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  @override
  Future<UserProfile> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const UserProfile(
      id: '123',
      name: 'John Doe',
      email: 'john.doe@example.com',
      avatarUrl: 'https://example.com/avatar.jpg',
    );
  }
}
