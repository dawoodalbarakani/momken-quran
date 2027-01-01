import 'package:flutter_test/flutter_test.dart';
import 'package:momken_quran/data/reading_plan_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('khatma plans accept only the supported durations and calculate targets', () async {
    final startedAt = DateTime(2027, 1, 1, 9);
    await ReadingPlanStore.startPlan(30, now: startedAt);

    final plan = await ReadingPlanStore.activePlan();
    expect(plan, isNotNull);
    expect(plan!.durationDays, 30);
    expect(plan.pagesPerDay, closeTo(20.13, 0.01));
    expect(plan.pagesRemaining, 604);
    expect(plan.dayNumberAt(DateTime(2027, 1, 2)), 2);
    expect(plan.endsAt, DateTime(2027, 1, 31));

    await expectLater(
      ReadingPlanStore.startPlan(20, now: startedAt),
      throwsArgumentError,
    );
  });

  test('malformed or unsupported saved khatma plans are ignored', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'reader.khatma.plan.v1',
      '{"durationDays":0,"startedAt":"2027-01-01T00:00:00.000","pagesRead":[]}',
    );

    expect(await ReadingPlanStore.activePlan(), isNull);
  });

  test('daily reading counts unique pages and plan progress persists', () async {
    final start = DateTime(2027, 1, 1, 8);
    await ReadingPlanStore.startPlan(45, now: start);
    await ReadingPlanStore.recordPageRead(1, now: start);
    await ReadingPlanStore.recordPageRead(1, now: start.add(const Duration(minutes: 2)));
    await ReadingPlanStore.recordPageRead(2, now: start.add(const Duration(minutes: 4)));
    await ReadingPlanStore.recordPageRead(2, now: DateTime(2027, 1, 2, 8));
    await ReadingPlanStore.recordPageRead(605, now: start);

    final plan = await ReadingPlanStore.activePlan();
    expect(plan!.pagesRead, {1, 2});
    expect(plan.pagesRemaining, 602);

    final days = await ReadingPlanStore.dailyProgress(
      days: 2,
      now: DateTime(2027, 1, 2, 12),
    );
    expect(days.map((day) => day.pagesRead).toList(), [2, 1]);
  });

  test('pages read before or after the khatma dates are not counted in its progress', () async {
    await ReadingPlanStore.recordPageRead(10, now: DateTime(2026, 12, 31));
    await ReadingPlanStore.startPlan(60, now: DateTime(2027, 1, 1));
    await ReadingPlanStore.recordPageRead(11, now: DateTime(2027, 1, 1));
    await ReadingPlanStore.recordPageRead(12, now: DateTime(2027, 3, 5));

    expect((await ReadingPlanStore.activePlan())!.pagesRead, {11});
    final days = await ReadingPlanStore.dailyProgress(
      days: 2,
      now: DateTime(2027, 1, 1),
    );
    expect(days.map((day) => day.pagesRead).toList(), [1, 1]);
  });
}
