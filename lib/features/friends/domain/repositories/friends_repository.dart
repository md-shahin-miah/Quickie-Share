import '../entities/friend.dart';

abstract interface class FriendsRepository {
  List<Friend> get current;
  Stream<List<Friend>> watch();
  Friend? byId(String id);
  Future<void> upsert(Friend friend);
  Future<void> remove(String id);
}
