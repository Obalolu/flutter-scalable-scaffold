import 'dart:io';

/// Gives each environment its own app id and name, so they install side by
/// side. Returns what it couldn't do, for a person to finish.
List<String> addNativeFlavors(String root, String title, List<String> flavors) => [
  if (Directory('$root/android').existsSync() && !_android(root, title, flavors))
    'Android flavors need adding by hand: references/flavors.md.',
  if (Directory('$root/ios').existsSync() && !_ios(root, title, flavors))
    'iOS flavors need adding by hand: references/flavors.md.',
];

/// "Shop" in prod, "Shop dev" in dev.
String _label(String title, String flavor) => flavor == 'prod' ? title : '$title $flavor';

bool _android(String root, String title, List<String> flavors) {
  final gradle = File('$root/android/app/build.gradle.kts');
  final manifest = File('$root/android/app/src/main/AndroidManifest.xml');
  if (!gradle.existsSync() || !manifest.existsSync()) return false;
  const mark = '    buildTypes {';
  final text = gradle.readAsStringSync(), xml = manifest.readAsStringSync();
  final label = RegExp('android:label="[^"]*"');
  if (!text.contains(mark) || !label.hasMatch(xml)) return false;

  final blocks = [
    for (final f in flavors)
      [
        '        create("$f") {',
        '            dimension = "env"',
        if (f != 'prod') '            applicationIdSuffix = ".$f"',
        '            manifestPlaceholders["appLabel"] = "${_label(title, f)}"',
        '        }',
      ].join('\n'),
  ].join('\n');
  gradle.writeAsStringSync(
    text.replaceFirst(
      mark,
      '    flavorDimensions += "env"\n    productFlavors {\n$blocks\n    }\n\n$mark',
    ),
  );
  manifest.writeAsStringSync(xml.replaceFirst(label, r'android:label="${appLabel}"'));
  return true;
}

/// Xcode's version: Debug, Profile and Release each get a copy for every
/// flavor, and every flavor gets a scheme.
bool _ios(String root, String title, List<String> flavors) {
  final project = File('$root/ios/Runner.xcodeproj/project.pbxproj');
  final schemes = '$root/ios/Runner.xcodeproj/xcshareddata/xcschemes';
  final scheme = File('$schemes/Runner.xcscheme');
  final plist = File('$root/ios/Runner/Info.plist');
  if (!project.existsSync() || !scheme.existsSync() || !plist.existsSync()) return false;

  final block = RegExp(
    r'\t\t([0-9A-F]{24}) /\* (Debug|Profile|Release) \*/ = \{\n'
    r'\t\t\tisa = XCBuildConfiguration;[\s\S]*?\n\t\t\};\n',
  );
  final shownName = RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*');
  var text = project.readAsStringSync();
  final info = plist.readAsStringSync();
  if (!block.hasMatch(text) || !shownName.hasMatch(info)) return false;

  var next = 0;
  final copies = <String, List<(String, String)>>{};
  text = text.replaceAllMapped(block, (m) {
    final all = m[0]!, id = m[1]!, kind = m[2]!;
    // The app itself, not its tests or the project-wide settings.
    final isApp = all.contains('INFOPLIST_FILE = Runner/Info.plist;');
    String named(String config, String label) => !isApp
        ? config
        : config.replaceFirst(
            'buildSettings = {\n',
            'buildSettings = {\n\t\t\t\tAPP_DISPLAY_NAME = "$label";\n',
          );
    final out = StringBuffer(named(all, title));
    for (final flavor in flavors) {
      final number = (next++).toRadixString(16).toUpperCase().padLeft(8, '0');
      final fresh = 'F1A0F1A0F1A0F1A0$number', label = '$kind-$flavor';
      (copies[id] ??= []).add((fresh, label));
      var copy = all
          .replaceFirst('$id /* $kind */', '$fresh /* $label */')
          .replaceFirst('\t\t\tname = $kind;', '\t\t\tname = "$label";');
      if (isApp && flavor != 'prod') {
        copy = copy.replaceFirstMapped(
          RegExp('PRODUCT_BUNDLE_IDENTIFIER = "?([^";]+)"?;'),
          (b) => 'PRODUCT_BUNDLE_IDENTIFIER = "${b[1]}.$flavor";',
        );
      }
      out.write(named(copy, _label(title, flavor)));
    }
    return '$out';
  });
  for (final MapEntry(key: id, value: added) in copies.entries) {
    text = text.replaceFirstMapped(
      RegExp('\\t\\t\\t\\t$id /\\* \\w+ \\*/,\\n'),
      (m) => m[0]! + [for (final (fresh, label) in added) '\t\t\t\t$fresh /* $label */,\n'].join(),
    );
  }
  project.writeAsStringSync(text);
  plist.writeAsStringSync(info.replaceFirstMapped(shownName, (m) => '${m[1]}\$(APP_DISPLAY_NAME)'));
  for (final flavor in flavors) {
    File('$schemes/$flavor.xcscheme').writeAsStringSync(
      scheme.readAsStringSync().replaceAllMapped(
        RegExp('buildConfiguration = "(Debug|Profile|Release)"'),
        (m) => 'buildConfiguration = "${m[1]}-$flavor"',
      ),
    );
  }
  _podfile(root, flavors);
  return true;
}

/// CocoaPods has to be told which of the new ones are debug builds.
void _podfile(String root, List<String> flavors) {
  final file = File('$root/ios/Podfile');
  if (!file.existsSync()) return;
  file.writeAsStringSync(
    file.readAsStringSync().replaceFirstMapped(
      RegExp(r"  'Debug' => :debug,\n  'Profile' => :release,\n  'Release' => :release,\n"),
      (m) => [
        m[0]!,
        for (final f in flavors)
          "  'Debug-$f' => :debug,\n  'Profile-$f' => :release,\n  'Release-$f' => :release,\n",
      ].join(),
    ),
  );
}

/// iOS shows only the languages an app says it has.
void listIosLanguages(String root, List<String> languages) {
  final plist = File('$root/ios/Runner/Info.plist');
  if (!plist.existsSync()) return;
  final text = plist.readAsStringSync();
  if (text.contains('CFBundleLocalizations')) return;
  final list = [for (final l in languages) '\t\t<string>$l</string>\n'].join();
  plist.writeAsStringSync(
    text.replaceFirst(
      '<dict>\n',
      '<dict>\n\t<key>CFBundleLocalizations</key>\n\t<array>\n$list\t</array>\n',
    ),
  );
}
