import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import '../helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;
  late Box<bool> box;
  late FavoritesRepository repo;

  setUp(() async {
    env = await HiveTestEnv.create();
    box = await Hive.openBox<bool>('favorites');
    repo = FavoritesRepository(box: box);
  });

  tearDown(() => env.dispose());

  test('a plant is not a favorite until marked', () {
    expect(repo.isFavorite('tomato'), isFalse);
  });

  test('setFavorite(true) marks a plant favorite', () async {
    await repo.setFavorite('tomato', true);
    expect(repo.isFavorite('tomato'), isTrue);
  });

  test('setFavorite(false) un-marks a favorite plant', () async {
    await repo.setFavorite('tomato', true);
    await repo.setFavorite('tomato', false);
    expect(repo.isFavorite('tomato'), isFalse);
  });

  test('favoriteIds lists every marked plant id', () async {
    await repo.setFavorite('tomato', true);
    await repo.setFavorite('mango', true);
    expect(repo.favoriteIds.toSet(), {'tomato', 'mango'});
  });

  test('favorites persist across repository instances sharing the same box', () async {
    await repo.setFavorite('tomato', true);
    final reopened = FavoritesRepository(box: box);
    expect(reopened.isFavorite('tomato'), isTrue);
  });
}
