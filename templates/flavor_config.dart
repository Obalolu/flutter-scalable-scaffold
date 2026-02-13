enum Flavor { dev, prod }

class FlavorConfig {
  final Flavor flavor;
  final String name;
  final String baseUrl;

  static FlavorConfig? _instance;

  factory FlavorConfig({
    required Flavor flavor,
    required String name,
    required String baseUrl,
  }) {
    _instance ??= FlavorConfig._internal(
      flavor: flavor,
      name: name,
      baseUrl: baseUrl,
    );
    return _instance!;
  }

  FlavorConfig._internal({
    required this.flavor,
    required this.name,
    required this.baseUrl,
  });

  static FlavorConfig get instance => _instance!;

  static bool get isDev => _instance?.flavor == Flavor.dev;
  static bool get isProd => _instance?.flavor == Flavor.prod;
}
