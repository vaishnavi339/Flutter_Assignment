import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'src/app/app.dart';
import 'src/config/app_config.dart';
import 'src/core/performance_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    // Prints the name of every widget that is marked dirty and rebuilt.
    // Visible in the "Debug Console" — search for "Rebuilt" to filter.
    debugPrintRebuildDirtyWidgets = true;

    // Paints a rotating colour overlay on each RepaintBoundary layer so you
    // can visually confirm which subtrees are isolated on the GPU.
    // Flip to true when you want to inspect layer boundaries on device.
    debugRepaintRainbowEnabled = false;

    PerformanceObserver.attach();
  }

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const ProviderScope(child: App()));
}
