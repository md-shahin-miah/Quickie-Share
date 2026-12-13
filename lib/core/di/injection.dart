import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/connectivity/data/repositories/connectivity_repository_impl.dart';
import '../../features/connectivity/domain/repositories/connectivity_repository.dart';
import '../../features/connectivity/domain/usecases/connectivity_usecases.dart';
import '../../features/files/data/datasources/media_library_data_source.dart';
import '../../features/files/data/repositories/media_repository_impl.dart';
import '../../features/files/domain/repositories/media_repository.dart';
import '../../features/files/domain/usecases/media_usecases.dart';
import '../../features/friends/data/repositories/friends_repository_impl.dart';
import '../../features/friends/domain/repositories/friends_repository.dart';
import '../../features/friends/domain/usecases/friends_usecases.dart';
import '../../features/group_share/data/repositories/group_repository_impl.dart';
import '../../features/group_share/domain/repositories/group_repository.dart';
import '../../features/group_share/domain/usecases/group_usecases.dart';
import '../../features/history/data/repositories/history_repository_impl.dart';
import '../../features/history/domain/repositories/history_repository.dart';
import '../../features/history/domain/usecases/history_usecases.dart';
import '../../features/history/domain/usecases/record_finished_transfers.dart';
import '../../features/phone_clone/data/repositories/clone_repository_impl.dart';
import '../../features/phone_clone/domain/repositories/clone_repository.dart';
import '../../features/phone_clone/domain/usecases/clone_usecases.dart';
import '../../features/profile/data/datasources/profile_local_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/profile_usecases.dart';
import '../../features/transfer/data/datasources/ble_data_source.dart';
import '../../features/transfer/data/datasources/identity_data_source.dart';
import '../../features/transfer/data/datasources/network_data_source.dart';
import '../../features/transfer/data/datasources/save_location_data_source.dart';
import '../../features/transfer/data/repositories/discovery_repository_impl.dart';
import '../../features/transfer/data/repositories/transfer_repository_impl.dart';
import '../../features/transfer/domain/repositories/transfer_repository.dart';
import '../../features/transfer/domain/usecases/transfer_usecases.dart';
import '../../features/web_share/data/repositories/web_share_repository_impl.dart';
import '../../features/web_share/domain/repositories/web_share_repository.dart';
import '../../features/web_share/domain/usecases/web_share_usecases.dart';
import '../platform/platform_bridge.dart';

/// Service locator. Riverpod providers read from here, so widgets never
/// construct data-layer objects themselves.
final GetIt sl = GetIt.instance;

/// Settings → High-speed mode (Wi-Fi Direct, 5 GHz). Off by default.
const highSpeedPrefKey = 'settings.highSpeed';

/// Settings → Sound when done. On by default.
const doneSoundPrefKey = 'settings.doneSound';

Future<void> configureDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  final bridge = PlatformBridge()
    ..highSpeed = prefs.getBool(highSpeedPrefKey) ?? false
    ..doneSound = prefs.getBool(doneSoundPrefKey) ?? true;
  sl.registerSingleton<PlatformBridge>(bridge);
  final sdkInt = await bridge.sdkInt();
  final model = await bridge.deviceModel();

  // Data sources
  final identity = await IdentityDataSource(prefs).load();
  sl.registerSingleton<NetworkDataSource>(
    NetworkDataSource(identity: identity, bridge: bridge),
  );
  sl.registerLazySingleton(() => SaveLocationDataSource(sl(), sl()));
  sl.registerLazySingleton(() => BleDataSource(sl()));
  sl.registerLazySingleton(() => MediaLibraryDataSource());

  // Repositories
  sl.registerSingleton<ProfileRepository>(
    ProfileRepositoryImpl(ProfileLocalDataSource(prefs), deviceModel: model),
  );
  sl.registerLazySingleton<FriendsRepository>(() => FriendsRepositoryImpl(sl()));
  sl.registerLazySingleton<HistoryRepository>(() => HistoryRepositoryImpl(sl()));
  sl.registerLazySingleton<ConnectivityRepository>(
    () => ConnectivityRepositoryImpl(sl(), sdkInt: sdkInt),
  );
  sl.registerLazySingleton<MediaRepository>(() => MediaRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton<TransferRepositoryImpl>(
    () => TransferRepositoryImpl(
      network: sl(),
      saveLocation: sl(),
      bridge: sl(),
      profile: sl(),
      friends: sl(),
      ble: sl(),
      discovery: sl(),
    ),
  );
  sl.registerLazySingleton<TransferRepository>(() => sl<TransferRepositoryImpl>());
  sl.registerLazySingleton<DiscoveryRepository>(
    () => DiscoveryRepositoryImpl(sl(), sl(), sl()),
  );
  sl.registerLazySingleton<CloneRepository>(() => CloneRepositoryImpl(sl()));
  sl.registerLazySingleton<GroupRepository>(
    () => GroupRepositoryImpl(network: sl(), transfers: sl(), bridge: sl()),
  );
  sl.registerLazySingleton<WebShareRepository>(
    () => WebShareRepositoryImpl(
      transfers: sl(),
      saveLocation: sl(),
      bridge: sl(),
      history: sl(),
    ),
  );

  // Use cases
  sl
    ..registerFactory(() => GetProfile(sl()))
    ..registerFactory(() => WatchProfile(sl()))
    ..registerFactory(() => UpdateProfile(sl()))
    ..registerFactory(() => CompleteOnboarding(sl()))
    ..registerFactory(() => GetFriends(sl()))
    ..registerFactory(() => WatchFriends(sl()))
    ..registerFactory(() => SaveFriend(sl()))
    ..registerFactory(() => RemoveFriend(sl()))
    ..registerFactory(() => IsTrusted(sl()))
    ..registerFactory(() => GetHistory(sl()))
    ..registerFactory(() => WatchHistory(sl()))
    ..registerFactory(() => AddHistoryRecord(sl()))
    ..registerFactory(() => ClearHistory(sl()))
    ..registerFactory(() => const ComputeHistoryTotals())
    ..registerLazySingleton(() => RecordFinishedTransfers(sl(), sl()))
    ..registerFactory(() => CheckConnection(sl()))
    ..registerFactory(() => RequestPermission(sl()))
    ..registerFactory(() => OpenSystemSettings(sl()))
    ..registerFactory(() => OpenBluetoothSettings(sl()))
    ..registerFactory(() => TurnOn(sl()))
    ..registerFactory(() => GetMediaCounts(sl()))
    ..registerFactory(() => LoadMediaPage(sl()))
    ..registerFactory(() => LoadThumbnail(sl()))
    ..registerFactory(() => ResolveMediaItem(sl()))
    ..registerFactory(() => PickDocuments(sl()))
    ..registerFactory(() => SendApps(sl()))
    ..registerFactory(() => SendContacts(sl()))
    ..registerFactory(() => TakeSharedFiles(sl()))
    ..registerFactory(() => StartTransferServices(sl()))
    ..registerFactory(() => WatchTransfers(sl()))
    ..registerFactory(() => WatchNearbyDevices(sl()))
    ..registerFactory(() => SendFiles(sl()))
    ..registerFactory(() => ControlTransfer(sl()))
    ..registerFactory(() => WatchIncomingOffers(sl()))
    ..registerFactory(() => RespondToOffer(sl()))
    ..registerFactory(() => ReceiveMode(sl()))
    ..registerFactory(() => GetSaveLocation(sl()))
    ..registerFactory(() => ResolveScan(sl(), sl()))
    ..registerFactory(() => HostGroup(sl()))
    ..registerFactory(() => SendToGroup(sl()))
    ..registerFactory(() => JoinGroup(sl()))
    ..registerFactory(() => BrowserShare(sl()))
    ..registerFactory(() => GetCloneInventory(sl()))
    ..registerFactory(() => RequestContactsAccess(sl()))
    ..registerFactory(() => PrepareClone(sl()))
    ..registerFactory(() => const EstimateClone())
    ..registerFactory(() => AppsRestore(sl()));
}
