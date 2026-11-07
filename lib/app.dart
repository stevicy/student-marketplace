import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/marketplace/marketplace_screen.dart';
import 'screens/messages/messages_screen.dart';

class MarketplaceApp extends StatelessWidget {
  const MarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CampusMart',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const _HomeShell(),
  );
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: index,
      children: [
        MarketplaceScreen(onOpenMessages: () => setState(() => index = 1)),
        const MessagesScreen(),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) => setState(() => index = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Marketplace'),
        NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Messages'),
      ],
    ),
  );
}
