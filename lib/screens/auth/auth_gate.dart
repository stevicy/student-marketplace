import 'package:flutter/material.dart';

import '../../data/auth_store.dart';
import '../marketplace/marketplace_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<void> _load = AuthStore.instance.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
        future: _load,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return AnimatedBuilder(
            animation: AuthStore.instance,
            builder: (context, _) => AuthStore.instance.isSignedIn
                ? const MarketplaceScreen()
                : const LoginScreen(),
          );
        },
      );
}
