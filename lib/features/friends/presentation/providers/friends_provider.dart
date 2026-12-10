import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/friend.dart';
import '../../domain/usecases/friends_usecases.dart';

class FriendsNotifier extends Notifier<List<Friend>> {
  @override
  List<Friend> build() {
    final sub = sl<WatchFriends>()(const NoParams()).listen((f) => state = f);
    ref.onDispose(sub.cancel);
    return sl<GetFriends>()();
  }

  Future<void> save(Friend friend) => sl<SaveFriend>()(friend);
  Future<void> remove(String id) => sl<RemoveFriend>()(id);

  Friend? byId(String id) {
    for (final f in state) {
      if (f.id == id) return f;
    }
    return null;
  }
}

final friendsProvider = NotifierProvider<FriendsNotifier, List<Friend>>(
  FriendsNotifier.new,
);
