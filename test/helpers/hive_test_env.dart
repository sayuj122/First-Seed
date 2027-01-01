import 'dart:io';
import 'package:hive_ce/hive.dart';

/// Points Hive at a fresh temp directory so each test is isolated from
/// every other test and from the real app's data.
class HiveTestEnv {
  HiveTestEnv._(this._dir);
  final Directory _dir;

  static Future<HiveTestEnv> create() async {
    final dir = await Directory.systemTemp.createTemp('first_seed_hive_test_');
    Hive.init(dir.path);
    return HiveTestEnv._(dir);
  }

  Future<void> dispose() async {
    await Hive.close();
    await _dir.delete(recursive: true);
  }
}
