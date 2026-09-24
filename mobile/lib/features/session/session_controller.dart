import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:why_not/core/network/api_client.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/network/why_not_api.dart';
import 'package:why_not/core/storage/local_cache.dart';
import 'package:why_not/core/storage/token_storage.dart';
import 'package:why_not/shared/models/models.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
final localCacheProvider = Provider<LocalCache>((ref) => LocalCache());

final authEventsProvider = Provider<ValueNotifier<int>>((ref) {
  final events = ValueNotifier<int>(0);
  ref.onDispose(events.dispose);
  return events;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(ref.watch(tokenStorageProvider), ref.watch(authEventsProvider));
  return client;
});

final apiProvider = Provider<WhyNotApi>((ref) {
  return WhyNotApi(ref.watch(apiClientProvider), ref.watch(tokenStorageProvider));
});

enum AuthStatus { loading, authenticated, unauthenticated }

class SessionState {
  const SessionState({required this.status, this.user, this.offline = false});

  final AuthStatus status;
  final UserModel? user;
  final bool offline;

  const SessionState.loading() : this(status: AuthStatus.loading);
  const SessionState.signedOut() : this(status: AuthStatus.unauthenticated);
}

class SessionController extends StateNotifier<SessionState> {
  SessionController({required this.api, required this.storage, required this.cache, required ValueNotifier<int> authEvents})
      : super(const SessionState.loading()) {
    authEvents.addListener(_onAuthLost);
    _detach = () => authEvents.removeListener(_onAuthLost);
  }

  final WhyNotApi api;
  final TokenStorage storage;
  final LocalCache cache;
  late final VoidCallback _detach;

  Future<void> bootstrap() async {
    final access = await storage.readAccess();
    if (access == null) {
      state = const SessionState.signedOut();
      return;
    }
    try {
      final user = await api.me();
      await cache.saveUser(user);
      state = SessionState(status: AuthStatus.authenticated, user: user);
    } on ApiException catch (error) {
      if (error.isNetwork) {
        final cached = await cache.readUser();
        if (cached != null) {
          state = SessionState(status: AuthStatus.authenticated, user: cached, offline: true);
          return;
        }
      }
      await storage.clear();
      state = const SessionState.signedOut();
    }
  }

  Future<void> login(String email, String password) async {
    final user = await api.login(email, password);
    await cache.saveUser(user);
    state = SessionState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String birthDate,
  }) async {
    final user = await api.register(
      name: name,
      username: username,
      email: email,
      password: password,
      birthDate: birthDate,
    );
    await cache.saveUser(user);
    state = SessionState(status: AuthStatus.authenticated, user: user);
  }

  void setUser(UserModel user) {
    state = SessionState(status: AuthStatus.authenticated, user: user, offline: state.offline);
    cache.saveUser(user);
  }

  Future<void> logout() async {
    await api.logout();
    await cache.clear();
    state = const SessionState.signedOut();
  }

  void _onAuthLost() {
    if (state.status != AuthStatus.authenticated) return;
    state = const SessionState.signedOut();
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }
}

final sessionProvider = StateNotifierProvider<SessionController, SessionState>((ref) {
  final controller = SessionController(
    api: ref.watch(apiProvider),
    storage: ref.watch(tokenStorageProvider),
    cache: ref.watch(localCacheProvider),
    authEvents: ref.watch(authEventsProvider),
  );
  controller.bootstrap();
  return controller;
});
