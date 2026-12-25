import 'options.dart';
import 'words.dart';

/// Keeps the lines whose `// #if x` blocks apply. `!x` means "without x".
String choose(String text, Set<String> flags) {
  final open = <bool>[];
  final out = <String>[];
  for (final line in text.split('\n')) {
    final mark = line.trim();
    if (mark.startsWith('// #if ')) {
      final flag = mark.substring(7);
      open.add(flag.startsWith('!') ? !flags.contains(flag.substring(1)) : flags.contains(flag));
    } else if (mark == '// #endif') {
      if (open.isEmpty) throw StateError('An #endif has no #if.');
      open.removeLast();
    } else if (!open.contains(false)) {
      out.add(line);
    }
  }
  if (open.isNotEmpty) throw StateError('An #if is never closed.');
  return out.join('\n');
}

/// Puts the app's own names in place of the templates' stand-ins.
String fill(String text, Options o, {required String material, required String flutter}) => text
    .replaceAll('package:material_ui/material_ui.dart', material)
    .replaceAll('scaffold_app', o.name)
    .replaceAll('SCAFFOLD_TITLE', o.title)
    .replaceAll('SCAFFOLD_FLUTTER', flutter)
    .replaceAll('SAMPLE_TITLE', spaced(o.feature))
    // "Sample data" in comments is English, not the feature.
    .replaceAllMapped(RegExp('([Ss])ample data'), (m) => '${m[1]}\u0000')
    .replaceAll('Sample', pascal(o.feature))
    .replaceAll(RegExp('sample(?=[A-Z])'), camel(o.feature))
    .replaceAll('sample', o.feature)
    .replaceAll('\u0000', 'ample data');
