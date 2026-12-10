import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/chat_store.dart';
import 'data/marketplace_store.dart';
import 'screens/auth/auth_gate.dart';

class MarketplaceApp extends StatelessWidget {
  const MarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'CampusMart',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      );
}

Future<void> initializeDemoStores() async {
  await MarketplaceStore.instance.load();
  await ChatStore.instance.load();
}
