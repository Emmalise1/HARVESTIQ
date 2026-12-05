import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'cloud_store.dart';

class FirestoreCloudStore implements CloudStore {
  FirestoreCloudStore({FirebaseFirestore? firestore, this.uidProvider})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final String Function()? uidProvider;

  String? get _ownerId => uidProvider?.call() ?? FirebaseAuth.instance.currentUser?.uid;

  @override
  bool get isSignedIn => _ownerId != null;

  @override
  String? get ownerId => _ownerId;

  CollectionReference<Map<String, dynamic>> _collection(RecordKind kind, String uid) =>
      _firestore.collection('users').doc(uid).collection(kind.collection);

  @override
  Future<Map<String, dynamic>?> read(RecordKind kind, String id) async {
    final uid = _requireOwner();
    try {
      final snapshot = await _collection(kind, uid).doc(id).get();
      final data = snapshot.data();
      if (data == null) return null;
      return data;
    } on FirebaseException catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<void> write(RecordKind kind, String id, Map<String, dynamic> data) async {
    final uid = _requireOwner();
    try {
      await _collection(kind, uid).doc(id).set(data);
    } on FirebaseException catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<void> delete(RecordKind kind, String id) async {
    final uid = _requireOwner();
    try {
      await _collection(kind, uid).doc(id).delete();
    } on FirebaseException catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<List<String>> listIds(RecordKind kind) async {
    final uid = _requireOwner();
    try {
      final snapshot = await _collection(kind, uid).get();
      return snapshot.docs.map((doc) => doc.id).toList();
    } on FirebaseException catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<void> writeUserProfile(Map<String, dynamic> profile) async {
    final uid = _requireOwner();
    try {
      await _firestore.collection('users').doc(uid).set(profile, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<void> deleteAllRecords() async {
    final uid = _requireOwner();
    try {
      for (final kind in RecordKind.values) {
        final ids = await listIds(kind);
        for (final id in ids) {
          await _collection(kind, uid).doc(id).delete();
        }
      }
      await _firestore.collection('users').doc(uid).delete();
    } on FirebaseException catch (error) {
      throw _translate(error);
    }
  }

  String _requireOwner() {
    final uid = _ownerId;
    if (uid == null) throw StateError('No signed in cloud account.');
    return uid;
  }

  Object _translate(FirebaseException error) {
    switch (error.code) {
      case 'unavailable':
      case 'network-request-failed':
      case 'deadline-exceeded':
        return const CloudOfflineException();
      case 'permission-denied':
        return StateError('The cloud database rejected this change. Check the security rules.');
      case 'unauthenticated':
        return StateError('Your cloud session has expired. Sign in again.');
      default:
        return StateError(error.message ?? 'The cloud database request failed.');
    }
  }
}
