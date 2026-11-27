import 'dart:async';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../services/auto_start_service.dart';
import '../services/fgs_bridge.dart';
import '../utils/theme.dart';
import 'nights_screen.dart';
import 'settings_screen.dart';
import 'tonight_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _index = 0;
  bool _checkingSchedule = false;
  StreamSubscription<String>? _events;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _events = FgsBridge.events.listen((event) {
      if (event == 'autoStartDue') unawaited(_checkSchedule());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSchedule());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_checkSchedule());
  }

  Future<void> _checkSchedule() async {
    if (!mounted ||
        _checkingSchedule ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _checkingSchedule = true;
    try {
      final services = AppServices.of(context);
      await AutoStartService().handleColdLaunch(
        settingsService: services.settings,
        recorder: services.recorder,
      );
    } finally {
      _checkingSchedule = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _events?.cancel();
    super.dispose();
  }

  static const _titles = ['Tonight', 'Nights', 'Settings'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(
        index: _index,
        children: const [TonightScreen(), NightsScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.25),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.nightlight_outlined),
            selectedIcon: Icon(Icons.nightlight, color: AppColors.accent),
            label: 'Tonight',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music, color: AppColors.accent),
            label: 'Nights',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune, color: AppColors.accent),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
