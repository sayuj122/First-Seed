import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/progress_repository.dart';
import '../helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;
  late ProgressRepository repo;

  setUp(() async {
    env = await HiveTestEnv.create();
    final box = await Hive.openBox<bool>('progress');
    repo = ProgressRepository(box: box);
  });

  tearDown(() => env.dispose());

  test('a step defaults to not done', () {
    expect(repo.isStepDone('tomato', 0), isFalse);
  });

  test('setStepDone(true) marks a step done', () async {
    await repo.setStepDone('tomato', 1, true);
    expect(repo.isStepDone('tomato', 1), isTrue);
  });

  test('setStepDone(false) marks a step not done again', () async {
    await repo.setStepDone('tomato', 1, true);
    await repo.setStepDone('tomato', 1, false);
    expect(repo.isStepDone('tomato', 1), isFalse);
  });

  test('tracks steps independently per plant', () async {
    await repo.setStepDone('tomato', 0, true);
    expect(repo.isStepDone('mango', 0), isFalse);
  });

  test('tracks steps independently per index', () async {
    await repo.setStepDone('tomato', 0, true);
    expect(repo.isStepDone('tomato', 1), isFalse);
  });

  test('completedCount counts only the done steps for that plant', () async {
    await repo.setStepDone('tomato', 0, true);
    await repo.setStepDone('tomato', 2, true);
    expect(repo.completedCount('tomato', 3), 2);
  });
}
