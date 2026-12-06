import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:erp_fi/auth/models/app_profile.dart';

enum SessionStatus { loading, signedOut, signedIn, missingProfile }

/// Tracks who is logged in and their role.
class SessionController extends ChangeNotifier {
  SessionController({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client {
    _subscription = _client.auth.onAuthStateChange.listen((data) {
      _loadProfile(data.session?.user);
    });
    _loadProfile(_client.auth.currentUser);
  }

  final SupabaseClient _client;
  late final StreamSubscription<AuthState> _subscription;

  SessionStatus _status = SessionStatus.loading;
  AppProfile? _profile;
  String? _loadedUserId;

  SessionStatus get status => _status;
  AppProfile? get profile => _profile;
  String? get email => _client.auth.currentUser?.email;

  Future<void> signIn({required String email, required String password}) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> _loadProfile(User? user) async {
    if (user == null) {
      _loadedUserId = null;
      _profile = null;
      _setStatus(SessionStatus.signedOut);
      return;
    }
    if (user.id == _loadedUserId && _profile != null) {
      return;
    }

    _loadedUserId = user.id;
    try {
      final row = await _client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (_loadedUserId != user.id) {
        return;
      }
      _profile = row == null ? null : AppProfile.fromMap(row);
      _setStatus(
        _profile == null
            ? SessionStatus.missingProfile
            : SessionStatus.signedIn,
      );
    } catch (_) {
      _profile = null;
      _setStatus(SessionStatus.missingProfile);
    }
  }

  void _setStatus(SessionStatus status) {
    _status = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Makes the [SessionController] available to every page, including pushed routes.
class SessionScope extends InheritedNotifier<SessionController> {
  const SessionScope({
    required SessionController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static SessionController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SessionScope>();
    assert(scope != null, 'SessionScope is missing above this widget.');
    return scope!.notifier!;
  }

  /// The logged-in staff member. Only call this inside signed-in pages.
  static AppProfile profileOf(BuildContext context) => of(context).profile!;
}
