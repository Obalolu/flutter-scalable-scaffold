// #if bloc
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
// #endif
// #if riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
// #endif
import 'package:material_ui/material_ui.dart';

// #if riverpod
import '../../../core/error/failure.dart';
// #endif
import '../../../core/validation/validators.dart';
import '../../../shared/widgets/message_view.dart';
import '../domain/sample_item.dart';
// #if bloc
import 'sample_cubit.dart';
// #endif
// #if riverpod
import 'sample_controller.dart';

// #endif

// #if bloc
class SampleScreen extends StatelessWidget {
  const SampleScreen({super.key, this.actions = const []});

  /// Buttons for the top bar, chosen by whoever opens this screen.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SampleCubit(GetIt.instance())..load(),
    child: SampleView(actions: actions),
  );
}

class SampleView extends StatelessWidget {
  const SampleView({super.key, this.actions = const []});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => BlocConsumer<SampleCubit, SampleState>(
    listenWhen: (_, state) => state is SampleReady && state.problem != null,
    listener: (context, state) {
      if (state case SampleReady(:final problem?)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(problem.message)));
      }
    },
    builder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text('SAMPLE_TITLE'),
        actions: [
          if (state is SampleReady)
            IconButton(
              tooltip: 'Add',
              icon: const Icon(Icons.add),
              onPressed: () async {
                final cubit = context.read<SampleCubit>();
                final title = await _askForTitle(context);
                if (title != null) await cubit.add(title);
              },
            ),
          ...actions,
        ],
      ),
      body: switch (state) {
        SampleLoading() => const Center(child: CircularProgressIndicator()),
        SampleFailed(:final message) => MessageView(
          message: message,
          action: 'Try again',
          onAction: () => context.read<SampleCubit>().load(),
        ),
        SampleReady(items: []) => const MessageView(message: 'Nothing here yet.'),
        SampleReady(:final items) => _Items(
          items: items,
          onRemove: context.read<SampleCubit>().remove,
        ),
      },
    ),
  );
}

// #endif
// #if riverpod
class SampleScreen extends ConsumerWidget {
  const SampleScreen({super.key, this.actions = const []});

  /// Buttons for the top bar, chosen by whoever opens this screen.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(sampleProvider);

    Future<void> attempt(Future<Failure?> change) async {
      final failure = await change;
      if (failure == null || !context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAMPLE_TITLE'),
        actions: [
          if (items.hasValue)
            IconButton(
              tooltip: 'Add',
              icon: const Icon(Icons.add),
              onPressed: () async {
                final title = await _askForTitle(context);
                if (title != null && context.mounted) {
                  await attempt(ref.read(sampleProvider.notifier).add(title));
                }
              },
            ),
          ...actions,
        ],
      ),
      body: switch (items) {
        AsyncData(value: []) => const MessageView(message: 'Nothing here yet.'),
        AsyncData(:final value) => _Items(
          items: value,
          onRemove: (id) => attempt(ref.read(sampleProvider.notifier).remove(id)),
        ),
        AsyncError(:final error, isLoading: false) => MessageView(
          message: error is Failure ? error.message : const Unexpected().message,
          action: 'Try again',
          onAction: () => ref.invalidate(sampleProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
// #endif

class _Items extends StatelessWidget {
  const _Items({required this.items, required this.onRemove});

  final List<SampleItem> items;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: items.length,
    itemBuilder: (context, index) {
      final item = items[index];
      return ListTile(
        key: ValueKey(item.id),
        title: Text(item.title),
        trailing: IconButton(
          tooltip: 'Remove ${item.title}',
          icon: const Icon(Icons.close),
          onPressed: () => onRemove(item.id),
        ),
      );
    },
  );
}

Future<String?> _askForTitle(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _TitleDialog());

class _TitleDialog extends StatefulWidget {
  const _TitleDialog();

  @override
  State<_TitleDialog> createState() => _TitleDialogState();
}

class _TitleDialogState extends State<_TitleDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _done() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _title.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add an item'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _title,
        autofocus: true,
        validator: Validators.required,
        onFieldSubmitted: (_) => _done(),
        decoration: const InputDecoration(labelText: 'Title'),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _done, child: const Text('Add')),
    ],
  );
}
