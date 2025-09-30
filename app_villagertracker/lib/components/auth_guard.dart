import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:flutter/material.dart';

class AuthGuard extends StatelessWidget {
  final Widget child;

  const AuthGuard({super.key, required this.child});

  Future<bool> _isAuthenticated() async {
    final token = await AuthStorage.instance.getAccessToken();
    return token != null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isAuthenticated(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          // Loading state
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data == true) {
          // User is authenticated → show the protected screen
          return child;
        } else {
          // User not authenticated → redirect & show message
          Future.microtask(() {
            if (context.mounted) {
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/welcome', (_) => false);
              Navigator.of(
                context,
              ).pushNamed('/login', arguments: {'reason': 'unauthorized'});
            }
          });

          // Show empty scaffold while redirect happens
          return const SizedBox.shrink();
        }
      },
    );
  }
}
