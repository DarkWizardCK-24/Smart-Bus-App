import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/app.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/config/env.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AssetRegistry.init();
  if (Env.hasSupabase) {
    try {
      await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseAnonKey);
    } catch (e) {
      debugPrint('Supabase init failed: $e');
    }
  }
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(const ProviderScope(retry: _noRetry, child: SmartBusApp()));
}

/// Errors are surfaced to the user with a retry button instead of silent
/// automatic retries.
Duration? _noRetry(int retryCount, Object error) => null;
