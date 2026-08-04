import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/bloc/auth_bloc.dart';
import 'user_profile_screen.dart';

/// Pestaña de perfil del usuario autenticado.
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthBloc, String?>(
      (bloc) => bloc.state.user?.uid,
    );
    if (uid == null) return const SizedBox.shrink();
    return UserProfileScreen(uid: uid, showSettingsAction: true);
  }
}
