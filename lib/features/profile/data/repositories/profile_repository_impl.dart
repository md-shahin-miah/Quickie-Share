import 'dart:async';

import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._local, {required String deviceModel})
    : _current = _local.read(deviceModel: deviceModel);

  final ProfileLocalDataSource _local;
  UserProfile _current;
  final _controller = StreamController<UserProfile>.broadcast();

  @override
  UserProfile get current => _current;

  @override
  Stream<UserProfile> watch() => _controller.stream;

  @override
  Future<void> save(UserProfile profile) async {
    _current = profile;
    _controller.add(profile);
    await _local.write(profile);
  }
}
