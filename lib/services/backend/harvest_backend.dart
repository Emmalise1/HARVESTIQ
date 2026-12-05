import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'cloud_auth.dart';
import 'cloud_store.dart';
import 'cloud_sync_service.dart';
import 'firebase_cloud_auth.dart';
import 'firestore_cloud_store.dart';
import 'sync_types.dart';

class HarvestBackend {
  HarvestBackend._({
    required this.cloudAvailable,
    required this.auth,
    required this.store,
    required this.diagnostic,
  }) {
    sync = store == null ? const LocalOnlySyncService() : CloudSyncService(store!);
  }

  factory HarvestBackend.withCloud({
    required CloudAuth auth,
    required CloudStore store,
    String diagnostic = '',
  }) => HarvestBackend._(
        cloudAvailable: true,
        auth: auth,
        store: store,
        diagnostic: diagnostic,
      );

  factory HarvestBackend.local({String diagnostic = ''}) => HarvestBackend._(
        cloudAvailable: false,
        auth: const UnavailableCloudAuth(),
        store: null,
        diagnostic: diagnostic,
      );

  static Future<HarvestBackend> create() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp().timeout(const Duration(seconds: 15));
      }
      final store = FirestoreCloudStore();
      return HarvestBackend._(
        cloudAvailable: true,
        auth: FirebaseCloudAuth(),
        store: store,
        diagnostic: '',
      );
    } catch (error) {
      debugPrint('HARVESTIQ cloud backend unavailable: $error');
      return HarvestBackend.local(
        diagnostic:
            'Firebase is not initialised for this build. Add the Firebase configuration for app id com.example.fertiliser_calculator and rebuild.',
      );
    }
  }

  final bool cloudAvailable;
  final CloudAuth auth;
  final CloudStore? store;
  final String diagnostic;
  late final SyncService sync;

  bool get isSignedIn => cloudAvailable && auth.currentSession != null;
}
