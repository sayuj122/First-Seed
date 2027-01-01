import 'package:hive_ce/hive.dart';

class FavoritesRepository {
  FavoritesRepository({required Box<bool> box}) : _box = box;
  final Box<bool> _box;

  bool isFavorite(String plantId) => _box.get(plantId, defaultValue: false) ?? false;

  Future<void> setFavorite(String plantId, bool isFavorite) {
    return isFavorite ? _box.put(plantId, true) : _box.delete(plantId);
  }

  List<String> get favoriteIds => _box.keys.cast<String>().toList();
}
