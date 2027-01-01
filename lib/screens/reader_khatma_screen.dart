import 'package:flutter/material.dart';
import 'package:momken_quran/data/reading_plan_store.dart';

class ReaderKhatmaScreen extends StatefulWidget {
  const ReaderKhatmaScreen({
    super.key,
    required this.currentPage,
    required this.onContinue,
  });

  final int currentPage;
  final VoidCallback onContinue;

  @override
  State<ReaderKhatmaScreen> createState() => _ReaderKhatmaScreenState();
}

class _ReaderKhatmaScreenState extends State<ReaderKhatmaScreen> {
  late Future<(KhatmaPlan?, List<ReadingDayProgress>)> _data;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _data = Future.wait<Object?>([
      ReadingPlanStore.activePlan(),
      ReadingPlanStore.dailyProgress(days: 7),
    ]).then((values) => (
          values[0] as KhatmaPlan?,
          values[1] as List<ReadingDayProgress>,
        ));
  }

  Future<void> _start(int days) async {
    await ReadingPlanStore.startPlan(days);
    await ReadingPlanStore.recordPageRead(widget.currentPage);
    if (!mounted) return;
    setState(_reload);
  }

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('الختمة وتقدم القراءة')),
          body: FutureBuilder<(KhatmaPlan?, List<ReadingDayProgress>)>(
            future: _data,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return const Center(child: Text('تعذر تحميل تقدم القراءة المحلي'));
              }
              final plan = snapshot.data!.$1;
              final days = snapshot.data!.$2;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('خطة ختم القرآن', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (plan == null)
                    const Text('اختر مدة الختمة لبدء تسجيل تقدمك على هذا الجهاز.')
                  else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('ختمة ${plan.durationDays} يومًا',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: plan.completion.clamp(0.0, 1.0),
                              color: colors.primary,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                            const SizedBox(height: 8),
                            Text('سُجل فتح ${plan.pagesRead.length} من 604 صفحة'),
                            Text('صفحات لم تُفتح ضمن الخطة: ${plan.pagesRemaining} • المعدل المستهدف: ${plan.pagesPerDay.toStringAsFixed(1)} صفحة يوميًا'),
                            Text('اليوم ${plan.dayNumberAt(DateTime.now()).clamp(1, plan.durationDays)} من ${plan.durationDays}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: widget.onContinue,
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text('متابعة القراءة من الصفحة ${widget.currentPage}'),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(plan == null ? 'اختر مدة الختمة' : 'بدء خطة جديدة',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final duration in [30, 45, 60])
                        OutlinedButton(
                          onPressed: () => _start(duration),
                          child: Text('ختمة ${duration} يومًا'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('القراءة خلال آخر 7 أيام',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final day in days)
                    Card(
                      child: ListTile(
                        dense: true,
                        title: Text(_dateLabel(day.date)),
                        subtitle: Text('${day.pagesRead} صفحة تم فتحها'),
                        trailing: Icon(
                          day.pagesRead > 0 ? Icons.check_circle_outline : Icons.radio_button_unchecked,
                          color: day.pagesRead > 0 ? colors.primary : colors.outline,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text(
                    'يعتمد هذا المؤشر على الصفحات التي فُتحت داخل التطبيق، وليس تأكيدًا بأن الصفحة قُرئت بالكامل. تُحفظ الإحصاءات محليًا على هذا الجهاز.',
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              );
            },
          ),
        ),
      );
  }
}