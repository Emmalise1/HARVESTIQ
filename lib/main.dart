import 'package:flutter/material.dart';

import 'app.dart';
import 'data/app_state.dart';
import 'services/backend/harvest_backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final backend = await HarvestBackend.create();
  final state = AppState(backend: backend);
  await state.initialise();
  runApp(HarvestIqApp(state: state));
}
