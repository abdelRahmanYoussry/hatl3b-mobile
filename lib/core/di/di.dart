import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../modules/auth/bloc/account_cubit.dart';
import '../../modules/auth/bloc/account_session.dart';
import '../../modules/auth/bloc/password_reset_cubit.dart';
import '../../modules/auth/bloc/sign_up_cubit.dart';
import '../../modules/content/repo/asset_content_repo.dart';
import '../../modules/content/repo/catalog_repo.dart';
import '../../modules/content/repo/content_repo.dart';
import '../../modules/content/repo/supabase_catalog_repo.dart';
import '../../modules/create_game/bloc/create_game_cubit.dart';
import '../../modules/create_game/bloc/new_game_cubit.dart';
import '../../modules/game/bloc/local_game_cubit.dart';
import '../../modules/game/engine/game_engine.dart';
import '../../modules/home/bloc/home_cubit.dart';
import '../../modules/games_store/bloc/my_games_cubit.dart';
import '../../modules/games_store/game_saver.dart';
import '../../modules/games_store/games_left_calculator.dart';
import '../../modules/games_store/repo/game_media_repo.dart';
import '../../modules/games_store/repo/games_repo.dart';
import '../../modules/games_store/repo/local_game_media_repo.dart';
import '../../modules/games_store/repo/local_games_repo.dart';
import '../../modules/games_store/repo/online_games_repo.dart';
import '../../modules/games_store/repo/supabase_online_games_repo.dart';
import '../../modules/online_room/bloc/room_cubit.dart';
import '../../modules/online_room/repo/room_repo.dart';
import '../../modules/online_room/repo/supabase_room_repo.dart';
import '../../modules/shop/bloc/shop_cubit.dart';
import '../../modules/shop/repo/demo_purchase_repo.dart';
import '../../modules/shop/repo/purchase_repo.dart';
import '../../modules/shop/repo/store_purchase_repo.dart';
import '../app/app_bloc.dart';
import '../cache/cache_helper.dart';
import '../config/game_config.dart';
import '../navigation/nav_obs.dart';
import '../remote/api_helper.dart';
import '../remote/in_app_purchase_store_gateway.dart';
import '../remote/store_config.dart';
import '../remote/store_gateway.dart';
import '../remote/supabase_config.dart';
import '../remote/supabase_gateway.dart';
import '../repos/account_repo.dart';
import '../repos/auth_repo.dart';
import '../repos/lang_repo.dart';
import '../repos/sound_repo.dart';
import '../sound/audio_sound_player.dart';
import '../sound/sound_player.dart';
import '../repos/mock_auth_repo.dart';
import '../repos/supabase_account_repo.dart';

final di = GetIt.instance;

/// Registration rules (same as drivethrough):
/// - core services & repos → singletons
/// - page blocs → factories (a fresh bloc each time a page opens)
Future<void> initDI() async {
  // ---------- core ----------
  di.registerSingleton<GameConfig>(GameConfig());
  di.registerLazySingleton(() => const GamesLeftCalculator());
  di.registerLazySingleton(() => GameEngine(config: di()));
  final prefs = await SharedPreferences.getInstance();
  di.registerSingleton(CacheHelper(prefs));
  di.registerSingleton(NavObs());
  di.registerSingleton(LangRepo(cacheHelper: di())..load());
  di.registerSingleton(SoundRepo(cacheHelper: di())..load());
  di.registerLazySingleton<SoundPlayer>(() => AudioSoundPlayer(settings: di()), dispose: (p) => p.dispose());
  di.registerLazySingleton<AuthRepo>(() => MockAuthRepo(cacheHelper: di()));
  final appBloc = AppBloc(authRepo: di());
  await appBloc.restoreSession();
  di.registerSingleton(appBloc);
  di.registerLazySingleton<ApiHelper>(
    () => DioApiHelper(tokenProvider: () => di<AppBloc>().token, langProvider: () => di<LangRepo>().lang),
  );

  // ---------- repos ----------
  di.registerLazySingleton<ContentRepo>(() => AssetContentRepo(loadAssetString: rootBundle.loadString));
  di.registerLazySingleton<GamesRepo>(
    () => LocalGamesRepo(
      cacheHelper: di(),
      // Online games belong to the signed-in account (none in an offline build).
      currentUserId: () => di.isRegistered<SupabaseGateway>() ? di<SupabaseGateway>().currentUserId : null,
    ),
  );
  di.registerLazySingleton<GameMediaRepo>(
    () => LocalGameMediaRepo(
      mediaRoot: () async => (await getApplicationSupportDirectory()).path,
      download: (url, savePath) => Dio().download(url, savePath),
    ),
  );

  // ---------- Supabase (only when built with env/dev.json, see SupabaseConfig) ----------
  if (SupabaseConfig.isConfigured) {
    di.registerLazySingleton<SupabaseGateway>(() => SupabaseClientGateway(Supabase.instance.client));
    di.registerLazySingleton<AccountRepo>(() => SupabaseAccountRepo(gateway: di(), cacheHelper: di()));
    di.registerLazySingleton<CatalogRepo>(() => SupabaseCatalogRepo(gateway: di()));
    di.registerLazySingleton<OnlineGamesRepo>(() => SupabaseOnlineGamesRepo(gateway: di()));
    di.registerLazySingleton<RoomRepo>(() => SupabaseRoomRepo(gateway: di()));
    di.registerLazySingleton<StoreGateway>(() => InAppPurchaseStoreGateway());
    // The demo shop for the closed test, until the store products exist.
    di.registerLazySingleton<PurchaseRepo>(
      () => StoreConfig.demoPurchases ? DemoPurchaseRepo(gateway: di()) : StorePurchaseRepo(store: di(), gateway: di()),
    );
  }

  // Saves games on the device and, for online games, on the server.
  di.registerLazySingleton(
    () => GameSaver(
      gamesRepo: di(),
      cacheHelper: di(),
      onlineGamesRepo: di.isRegistered<OnlineGamesRepo>() ? di<OnlineGamesRepo>() : null,
    ),
  );

  // ---------- blocs ----------
  di.registerFactory(
    () => HomeCubit(
      contentRepo: di(),
      gamesRepo: di(),
      catalogRepo: di.isRegistered<CatalogRepo>() ? di<CatalogRepo>() : null,
      onlineGamesRepo: di.isRegistered<OnlineGamesRepo>() ? di<OnlineGamesRepo>() : null,
      roomRepo: di.isRegistered<RoomRepo>() ? di<RoomRepo>() : null,
      cacheHelper: di(),
    ),
  );
  di.registerFactory(
    () =>
        CreateGameCubit(contentRepo: di(), gamesRepo: di(), gameEngine: di(), config: di(), gamesLeftCalculator: di()),
  );
  // One game on the board: plays it, times it and saves every step.
  di.registerFactory<GameCubit>(
    () => LocalGameCubit(
      gamesRepo: di(),
      contentRepo: di(),
      engine: di(),
      saver: di(),
      mediaRepo: di(),
      onlineGamesRepo: di.isRegistered<OnlineGamesRepo>() ? di<OnlineGamesRepo>() : null,
    ),
  );
  if (di.isRegistered<AccountRepo>()) {
    // The account is app-wide; the forgot-password flow is per screen.
    di.registerLazySingleton(() => AccountCubit(accountRepo: di()));
    di.registerFactory(() => PasswordResetCubit(accountRepo: di(), onSignedIn: () => di<AccountCubit>().restore()));
    di.registerFactory(() => SignUpCubit(accountRepo: di(), account: di()));
    // Follows the account on every screen: the store listens while signed in
    // (finishing purchases left open) and waiting games sync on sign-in.
    di.registerSingleton(
      AccountSession(
        account: di(),
        onSignedIn: () async {
          di<PurchaseRepo>().start();
          await di<GameSaver>().syncPending();
        },
        onSignedOut: () => di<PurchaseRepo>().stop(),
      )..start(),
    );
    // The player stays signed in: Supabase keeps the session on the device,
    // read it at start (not awaited, the splash runs meanwhile).
    unawaited(di<AccountCubit>().restore());
    di.registerFactory(() => ShopCubit(catalogRepo: di(), purchaseRepo: di(), onlineGamesRepo: di()));
  }
  if (di.isRegistered<OnlineGamesRepo>()) {
    di.registerFactory(
      () => MyGamesCubit(
        onlineGamesRepo: di(),
        gamesRepo: di(),
        roomRepo: di(),
        syncPending: di<GameSaver>().syncPending,
      ),
    );
  }
  if (di.isRegistered<CatalogRepo>()) {
    // The new-game form over Supabase (replaces CreateGameCubit with the new design).
    di.registerFactory(() => NewGameCubit(catalogRepo: di(), onlineGamesRepo: di(), gamesRepo: di(), baseConfig: di()));
  }
  if (di.isRegistered<RoomRepo>()) {
    di.registerFactory(
      () => RoomCubit(roomRepo: di(), catalogRepo: di(), currentUserId: () => di<SupabaseGateway>().currentUserId),
    );
  }
}
