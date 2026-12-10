import 'package:flutter/services.dart';

/// Read access to bundled pack files. Abstracted so tests can read from disk.
abstract class PackAssets {
  /// All asset paths that start with [prefix].
  Future<List<String>> list(String prefix);

  Future<String> loadString(String path);
}

class BundlePackAssets implements PackAssets {
  BundlePackAssets([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<List<String>> list(String prefix) async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    return manifest.listAssets().where((p) => p.startsWith(prefix)).toList()
      ..sort();
  }

  @override
  Future<String> loadString(String path) => _bundle.loadString(path);
}
