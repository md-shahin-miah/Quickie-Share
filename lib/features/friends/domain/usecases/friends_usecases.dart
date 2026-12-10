import '../../../../core/usecase/usecase.dart';
import '../entities/friend.dart';
import '../repositories/friends_repository.dart';

class GetFriends {
  const GetFriends(this._repo);
  final FriendsRepository _repo;
  List<Friend> call() => _repo.current;
}

class WatchFriends implements StreamUseCase<List<Friend>, NoParams> {
  const WatchFriends(this._repo);
  final FriendsRepository _repo;
  @override
  Stream<List<Friend>> call(NoParams params) => _repo.watch();
}

class SaveFriend implements UseCase<void, Friend> {
  const SaveFriend(this._repo);
  final FriendsRepository _repo;
  @override
  Future<void> call(Friend friend) => _repo.upsert(friend);
}

class RemoveFriend implements UseCase<void, String> {
  const RemoveFriend(this._repo);
  final FriendsRepository _repo;
  @override
  Future<void> call(String id) => _repo.remove(id);
}

class IsTrusted {
  const IsTrusted(this._repo);
  final FriendsRepository _repo;
  bool call(String deviceId) => _repo.byId(deviceId) != null;
}
