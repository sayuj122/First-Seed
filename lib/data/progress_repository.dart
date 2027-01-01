import 'package:hive_ce/hive.dart';

class ProgressRepository {
  ProgressRepository({required Box<bool> box}) : _box = box;
  final Box<bool> _box;

  String _key(String plantId, int stepIndex) => '$plantId:$stepIndex';

  bool isStepDone(String plantId, int stepIndex) =>
      _box.get(_key(plantId, stepIndex), defaultValue: false) ?? false;

  Future<void> setStepDone(String plantId, int stepIndex, bool isDone) {
    return isDone ? _box.put(_key(plantId, stepIndex), true) : _box.delete(_key(plantId, stepIndex));
  }

  int completedCount(String plantId, int totalSteps) {
    var count = 0;
    for (var i = 0; i < totalSteps; i++) {
      if (isStepDone(plantId, i)) count++;
    }
    return count;
  }
}
