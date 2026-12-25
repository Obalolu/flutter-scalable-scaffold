// #if auth
import '../../../core/error/result.dart';
import '../domain/auth_repository.dart';

/// Lets anyone in, until the app closes. For fake data and tests.
class MemoryAuthRepository extends AuthRepository {
  MemoryAuthRepository({bool signedIn = false}) {
    _signedIn = signedIn;
  }

  bool _signedIn = false;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<void> restore() async {}

  @override
  Future<Result<void>> signIn({required String email, required String password}) async {
    _signedIn = true;
    notifyListeners();
    return const Ok(null);
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
    notifyListeners();
  }
  // #if custom

  @override
  Future<String?> token() async => _signedIn ? 'fake' : null;

  @override
  Future<Result<String>> renew(String stale) async => const Ok('fake');
  // #endif
}
// #endif
