import 'package:flutter/material.dart';

import 'package:momken_quran/theme/momken_quran_theme.dart';
import 'package:momken_quran/screens/reader_database_record_sheet.dart';

/// Optional linguistic metadata. Values must come from a verified morphology
/// source; the reader never derives roots or grammatical labels from QVP text.
class ReaderWordLexicalDetails {
  const ReaderWordLexicalDetails({
    this.meaning,
    this.transliteration,
    this.lemma,
    this.stem,
    this.root,
    this.origin,
    this.partOfSpeech,
    this.grammar,
    this.segments = const [],
  });

  final String? meaning;
  final String? transliteration;
  final String? lemma;
  final String? stem;
  final String? root;
  final String? origin;
  final String? partOfSpeech;
  final String? grammar;
  final List<ReaderWordSegment> segments;
}

class ReaderWordSegment {
  const ReaderWordSegment({required this.text, required this.description});
  final String text;
  final String description;
}

class ReaderWordDetailsSheet extends StatelessWidget {
  const ReaderWordDetailsSheet({
    super.key,
    required this.wordText,
    required this.surahName,
    required this.ayahNumber,
    required this.wordNumber,
    required this.onClose,
    required this.onCopyWord,
    required this.onCopyAyah,
    required this.onSearchWord,
    this.wordCrop,
    this.lexicalDetails,
    this.selectedLetterDetails,
    this.ayahPreview,
    this.researchPreview,
    this.onSearchRoot,
    this.onShowDatabaseRecord,
  });

  final String wordText;
  final String surahName;
  final int ayahNumber;
  final int wordNumber;
  final VoidCallback onClose;
  final VoidCallback onCopyWord;
  final VoidCallback onCopyAyah;
  final VoidCallback onSearchWord;
  final Widget? wordCrop;
  final ReaderWordLexicalDetails? lexicalDetails;
  final String? selectedLetterDetails;
  final Widget? ayahPreview;
  final Widget? researchPreview;
  final VoidCallback? onSearchRoot;
  final ValueChanged<ReaderDatabaseRecord>? onShowDatabaseRecord;

  static String _arabicNumber(int value) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return value.toString().split('').map((digit) {
      final index = int.tryParse(digit);
      return index == null ? digit : digits[index];
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = lexicalDetails;
    final hasLexicalDetails = details != null &&
        ([details.meaning, details.transliteration, details.lemma, details.stem,
          details.root, details.origin, details.partOfSpeech, details.grammar]
            .any((value) => value != null && value.trim().isNotEmpty) ||
        details.segments.isNotEmpty);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20, 12, 20, 24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('word-sheet-close'),
                      tooltip: 'إغلاق',
                      onPressed: onClose,
                      icon: const Icon(Icons.close_rounded),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        wordText,
                        key: const ValueKey('word-sheet-title'),
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Text(
                    'سورة $surahName  •  الآية ${_arabicNumber(ayahNumber)}  •  الكلمة ${_arabicNumber(wordNumber)}',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (hasLexicalDetails)
                  _LexicalCard(details: details, onShowDatabaseRecord: onShowDatabaseRecord)
                else
                  _WordPreviewCard(wordCrop: wordCrop, wordText: wordText),
                if (researchPreview != null) ...[
                  const SizedBox(height: 16),
                  _InfoCard(child: researchPreview!),
                ],
                if (selectedLetterDetails != null &&
                    selectedLetterDetails!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _InfoCard(child: Text(selectedLetterDetails!)),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _CopyActionButton(
                        key: const ValueKey('word-sheet-copy-word'),
                        label: 'نسخ الكلمة',
                        onPressed: onCopyWord,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CopyActionButton(
                        key: const ValueKey('word-sheet-copy-ayah'),
                        label: 'نسخ الآية',
                        onPressed: onCopyAyah,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (details?.root != null &&
                    details!.root!.trim().isNotEmpty &&
                    onSearchRoot != null)
                  _SearchAction(
                    key: const ValueKey('word-sheet-search-root'),
                    title: 'البحث بالجذر (${details.root})',
                    subtitle: 'استكشاف كلمات مرتبطة بهذا الجذر في المصحف',
                    onPressed: onSearchRoot!,
                  ),
                _SearchAction(
                  key: const ValueKey('word-sheet-search-word'),
                  title: 'البحث عن هذه الكلمة في المصحف',
                  subtitle: 'عرض مواضع هذه الكلمة في القرآن الكريم',
                  onPressed: onSearchWord,
                  showDivider: details?.root != null &&
                      details!.root!.trim().isNotEmpty &&
                      onSearchRoot != null,
                ),
                if (ayahPreview != null) ...[
                  const SizedBox(height: 16),
                  _InfoCard(child: ayahPreview!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WordPreviewCard extends StatelessWidget {
  const _WordPreviewCard({required this.wordCrop, required this.wordText});
  final Widget? wordCrop;
  final String wordText;

  @override
  Widget build(BuildContext context) => _InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('الكلمة المحددة',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: MomkenQuranTheme.mutedInk,
                )),
            const SizedBox(height: 12),
            if (wordCrop != null)
              Center(child: wordCrop)
            else
              Text(wordText, textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      );
}

class _LexicalCard extends StatelessWidget {
  const _LexicalCard({required this.details, this.onShowDatabaseRecord});
  final ReaderWordLexicalDetails details;
  final ValueChanged<ReaderDatabaseRecord>? onShowDatabaseRecord;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chips = [
      if (details.lemma?.trim().isNotEmpty ?? false) ('الأصل', details.lemma!, 'word-lemma.db'),
      if (details.root?.trim().isNotEmpty ?? false) ('الجذر', details.root!, 'word-root.db'),
      if (details.stem?.trim().isNotEmpty ?? false) ('الصيغة الصرفية', details.stem!, 'word-stem.db'),
      if (details.origin?.trim().isNotEmpty ?? false) ('المصدر', details.origin!, 'بيانات إضافية'),
      if (details.partOfSpeech?.trim().isNotEmpty ?? false)
        ('النوع', details.partOfSpeech!, 'word morphology')
    ];

    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (details.meaning?.trim().isNotEmpty ?? false) ...[
            Text('المعنى اللفظي',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: MomkenQuranTheme.mutedInk,
                )),
            const SizedBox(height: 8),
            Text(details.meaning!,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: MomkenQuranTheme.ink,
                )),
          ],
          if (details.transliteration?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: 4),
            Text(details.transliteration!,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: MomkenQuranTheme.mutedInk,
                )),
          ],
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final chip in chips)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 104, maxWidth: 170),
                    child: Material(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: onShowDatabaseRecord == null
                            ? null
                            : () => onShowDatabaseRecord!(ReaderDatabaseRecord(
                                  category: 'بيانات صرفية',
                                  title: chip.$1,
                                  subtitle: 'تفاصيل الكلمة المحددة',
                                  fields: [
                                    ReaderDatabaseRecordField(label: chip.$1, value: chip.$2),
                                  ],
                                  source: chip.$3,
                                )),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(chip.$1, textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                )),
                              const SizedBox(height: 5),
                              Text(chip.$2, textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                )),
                              if (onShowDatabaseRecord != null) ...[
                                const SizedBox(height: 3),
                                Icon(Icons.open_in_new_rounded, size: 14,
                                  color: theme.colorScheme.primary),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (details.grammar?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: 20),
            Text('الإعراب والصرف',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: MomkenQuranTheme.mutedInk,
                )),
            const SizedBox(height: 8),
            Text(details.grammar!, style: theme.textTheme.bodyLarge),
          ],
          if (details.segments.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 8),
            Text('تقطيع الكلمة',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: MomkenQuranTheme.mutedInk,
                )),
            const SizedBox(height: 8),
            for (final segment in details.segments)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(
                    child: Text(segment.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: MomkenQuranTheme.mutedInk,
                        )),
                  ),
                  Text(segment.text,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      )),
                ]),
              ),
          ],
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
        ),
        child: child,
      );
}

class _CopyActionButton extends StatelessWidget {
  const _CopyActionButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.content_copy_rounded,
              size: 20,
              color: MomkenQuranTheme.forest,
            ),
          ],
        ),
      );
}

class _SearchAction extends StatelessWidget {
  const _SearchAction({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onPressed,
    this.showDivider = false,
  });
  final String title;
  final String subtitle;
  final VoidCallback onPressed;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          if (showDivider) const SizedBox(height: 12),
          if (showDivider) const Divider(height: 1),
          Material(
            color: Colors.transparent,
            child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            minVerticalPadding: 16,
            leading: const Icon(Icons.search_rounded,
                size: 30, color: MomkenQuranTheme.forest),
            title: Text(title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                )),
            subtitle: Text(subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: MomkenQuranTheme.mutedInk,
                )),
            onTap: onPressed,
            ),
          ),
        ],
      );
}
