import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfile {
  const GetProfile(this._repo);
  final ProfileRepository _repo;
  UserProfile call() => _repo.current;
}

class WatchProfile implements StreamUseCase<UserProfile, NoParams> {
  const WatchProfile(this._repo);
  final ProfileRepository _repo;
  @override
  Stream<UserProfile> call(NoParams params) => _repo.watch();
}

class UpdateProfile implements UseCase<void, UserProfile> {
  const UpdateProfile(this._repo);
  final ProfileRepository _repo;
  @override
  Future<void> call(UserProfile profile) {
    final name = profile.name.trim();
    return _repo.save(
      profile.copyWith(name: name.length > 30 ? name.substring(0, 30) : name),
    );
  }
}

class CompleteOnboarding implements UseCase<void, NoParams> {
  const CompleteOnboarding(this._repo);
  final ProfileRepository _repo;
  @override
  Future<void> call(NoParams params) =>
      _repo.save(_repo.current.copyWith(onboarded: true));
}
