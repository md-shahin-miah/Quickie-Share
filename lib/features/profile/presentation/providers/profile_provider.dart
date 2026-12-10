import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/profile_usecases.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  StreamSubscription<UserProfile>? _sub;

  @override
  UserProfile build() {
    _sub = sl<WatchProfile>()(const NoParams()).listen((p) => state = p);
    ref.onDispose(() => _sub?.cancel());
    return sl<GetProfile>()();
  }

  Future<void> update(UserProfile Function(UserProfile p) change) =>
      sl<UpdateProfile>()(change(state));

  Future<void> completeOnboarding() => sl<CompleteOnboarding>()(const NoParams());
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);
