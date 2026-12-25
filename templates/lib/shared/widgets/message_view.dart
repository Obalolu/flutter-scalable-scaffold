import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Empty, failed and lost screens: one sentence and one way forward.
class MessageView extends StatelessWidget {
  const MessageView({super.key, required this.message, this.action, this.onAction});

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpace.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.m,
        children: [
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          if (action case final action?) FilledButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    ),
  );
}

class MessagePage extends StatelessWidget {
  const MessagePage({super.key, required this.message, this.action, this.onAction});

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: MessageView(message: message, action: action, onAction: onAction),
    ),
  );
}
