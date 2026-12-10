import '../entities/user_profile.dart';

abstract interface class ProfileRepository {
  /// Loaded once at start-up; always available afterwards.
  UserProfile get current;
  Stream<UserProfile> watch();
  Future<void> save(UserProfile profile);
}
