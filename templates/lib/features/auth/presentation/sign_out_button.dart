// #if auth
import 'package:material_ui/material_ui.dart';

import '../domain/auth_repository.dart';

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key, required this.auth});

  final AuthRepository auth;

  @override
  Widget build(BuildContext context) =>
      IconButton(tooltip: 'Sign out', icon: const Icon(Icons.logout), onPressed: auth.signOut);
}
// #endif
