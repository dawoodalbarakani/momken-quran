import 'package:flutter/material.dart';

/// A normalized, presentation-only representation of one source database row.
/// Values are displayed verbatim; this widget never derives Quranic meanings.
class ReaderDatabaseRecord {
  const ReaderDatabaseRecord({
    required this.category,
    required this.title,
    this.subtitle,
    this.description,
    this.fields = const [],
    this.sections = const [],
    this.source,
  });

  final String category;
  final String title;
  final String? subtitle;
  final String? description;
  final List<ReaderDatabaseRecordField> fields;
  final List<ReaderDatabaseRecordSection> sections;
  final String? source;
}

class ReaderDatabaseRecordField {
  const ReaderDatabaseRecordField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class ReaderDatabaseRecordSection {
  const ReaderDatabaseRecordSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;
}

/// Reusable detail surface for an individual row from any Quran research DB.
class ReaderDatabaseRecordSheet extends StatelessWidget {
  const ReaderDatabaseRecordSheet({
    super.key,
    required this.record,
  });

  final ReaderDatabaseRecord record;

  static Future<void> show(
    BuildContext context, {
    required ReaderDatabaseRecord record,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => ReaderDatabaseRecordSheet(record: record),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * .82;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        record.category,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.menu_book_rounded,
                      color: colors.primary,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  record.title,
                  key: const ValueKey('database-record-title'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                    height: 1.35,
                  ),
                ),
                if (record.subtitle?.trim().isNotEmpty ?? false) ...[
                  const SizedBox(height: 5),
                  Text(
                    record.subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (record.description?.trim().isNotEmpty ?? false) ...[
                  const SizedBox(height: 16),
                  _RecordSurface(
                    child: Text(
                      record.description!,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.65),
                    ),
                  ),
                ],
                if (record.fields.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  for (final field in record.fields)
                    if (field.value.trim().isNotEmpty)
                      _RecordFieldTile(field: field),
                ],
                for (final section in record.sections)
                  if (section.items.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      section.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _RecordSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var index = 0; index < section.items.length; index++) ...[
                            if (index > 0) const Divider(height: 18),
                            SelectableText(
                              section.items[index],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.55,
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                if (record.source?.trim().isNotEmpty ?? false) ...[
                  const SizedBox(height: 16),
                  Text(
                    'مصدر السجل',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SelectableText(
                    record.source!,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('إغلاق التفاصيل'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecordFieldTile extends StatelessWidget {
  const _RecordFieldTile({required this.field});

  final ReaderDatabaseRecordField field;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _RecordSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              field.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              field.value,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordSurface extends StatelessWidget {
  const _RecordSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: child,
    );
  }
}
