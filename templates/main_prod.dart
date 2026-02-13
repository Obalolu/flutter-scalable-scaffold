import 'package:flutter/material.dart';
import 'flavors/flavor_config.dart';
import 'app.dart';
import 'core/di/dependency_injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlavorConfig(
    flavor: Flavor.prod,
    name: 'Production',
    baseUrl: 'https://api.example.com',
  );

  await setupDependencies();

  runApp(const App());
}
