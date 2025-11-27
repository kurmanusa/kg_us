import 'package:flutter/material.dart';
import 'public_profile_screen.dart';
import '../auth/auth_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthState.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not authenticated')),
      );
    }

    return PublicProfileScreen(userId: user.id);
  }
}
