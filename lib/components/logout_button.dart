import 'package:flutter/material.dart';

import 'package:ae2/services/auth_services.dart';

/// App bar button that signs out and returns to the login screen.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.logout),
      tooltip: 'Log out',
      onPressed: () {
        AuthService.logout();
        // Clear the whole back stack so Back can't return to admin screens.
        Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
      },
    );
  }
}
