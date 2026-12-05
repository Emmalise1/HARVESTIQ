class CloudSession {
  const CloudSession({required this.uid, required this.email, required this.displayName});

  final String uid;
  final String email;
  final String displayName;
}

class CloudAuthFailure implements Exception {
  const CloudAuthFailure(this.code, this.message);

  final String code;
  final String message;

  bool get isCancelled => code == 'cancelled';

  @override
  String toString() => message;
}

abstract class CloudAuth {
  bool get isAvailable;

  CloudSession? get currentSession;

  Future<void> sendPasswordResetEmail(String email);

  Future<CloudSession> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<CloudSession> signIn({required String email, required String password});

  Future<void> signOut();

  Future<void> updateDisplayName(String name);

  Future<void> updateEmail(String email);

  Future<void> deleteAccount();
}

class UnavailableCloudAuth implements CloudAuth {
  const UnavailableCloudAuth();

  @override
  bool get isAvailable => false;

  @override
  CloudSession? get currentSession => null;

  @override
  Future<CloudSession> signIn({required String email, required String password}) async {
    throw const CloudAuthFailure('unavailable', 'Cloud sign in is not configured.');
  }

  @override
  Future<CloudSession> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    throw const CloudAuthFailure('unavailable', 'Cloud registration is not configured.');
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    throw const CloudAuthFailure('unavailable', 'Cloud sign in is not configured.');
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> updateDisplayName(String name) async {}

  @override
  Future<void> updateEmail(String email) async {}

  @override
  Future<void> deleteAccount() async {
    throw const CloudAuthFailure('unavailable', 'Cloud sign in is not configured.');
  }
}
