import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/audio/audio_service.dart';
import 'router.dart';
import 'theme.dart';

class DoughnutSortApp extends ConsumerStatefulWidget {
  const DoughnutSortApp({super.key});

  @override
  ConsumerState<DoughnutSortApp> createState() => _DoughnutSortAppState();
}

class _DoughnutSortAppState extends ConsumerState<DoughnutSortApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = ref.read(audioServiceProvider);
    state == AppLifecycleState.resumed
        ? audio.onAppResumed()
        : audio.onAppPaused();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(musicSyncProvider);
    return MaterialApp.router(
      title: 'Doughnut Sort : Puzzle Game',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
