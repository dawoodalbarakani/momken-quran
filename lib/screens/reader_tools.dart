import 'package:flutter/material.dart';
import 'package:momken_quran/data/reader_preferences.dart';
import 'package:momken_quran/data/quran_text_provider.dart';
import 'package:momken_quran/data/reader_library_store.dart';
import 'package:qvp_flutter/qvp_flutter.dart';

const _surahNames = <String>[
  'الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام','الأعراف','الأنفال','التوبة','يونس',
  'هود','يوسف','الرعد','إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه',
  'الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء','النمل','القصص','العنكبوت','الروم',
  'لقمان','السجدة','الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر','غافر',
  'فصلت','الشورى','الزخرف','الدخان','الجاثية','الأحقاف','محمد','الفتح','الحجرات','ق',
  'الذاريات','الطور','النجم','القمر','الرحمن','الواقعة','الحديد','المجادلة','الحشر','الممتحنة',
  'الصف','الجمعة','المنافقون','التغابن','الطلاق','التحريم','الملك','القلم','الحاقة','المعارج',
  'نوح','الجن','المزمل','المدثر','القيامة','الإنسان','المرسلات','النبأ','النازعات','عبس',
  'التكوير','الانفطار','المطففين','الانشقاق','البروج','الطارق','الأعلى','الغاشية','الفجر','البلد',
  'الشمس','الليل','الضحى','الشرح','التين','العلق','القدر','البينة','الزلزلة','العاديات',
  'القارعة','التكاثر','العصر','الهمزة','الفيل','قريش','الماعون','الكوثر','الكافرون','النصر',
  'المسد','الإخلاص','الفلق','الناس'
];

class ReaderSettingsScreen extends StatelessWidget {
  const ReaderSettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.oledBlack,
    required this.onOledBlackChanged,
    required this.warmth,
    required this.onWarmthChanged,
    required this.dim,
    required this.onDimChanged,
    this.qvpSettings = const QvpReaderSettings(),
    this.onQvpSettingsChanged,
    this.onShowTajweedLegend,
    this.ornamentAttribution,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool oledBlack;
  final ValueChanged<bool> onOledBlackChanged;
  final double warmth;
  final ValueChanged<double> onWarmthChanged;
  final double dim;
  final ValueChanged<double> onDimChanged;
  final QvpReaderSettings qvpSettings;
  final ValueChanged<QvpReaderSettings>? onQvpSettingsChanged;
  final VoidCallback? onShowTajweedLegend;
  final String? ornamentAttribution;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedMode = isDark ? 'الوضع الداكن' : 'الوضع الفاتح';
    final pageAppearanceLabel = switch (qvpSettings.pageAppearance) {
      'light' => 'فاتح',
      'dark' => 'داكن',
      'paper' => 'ورقي',
      _ => 'تلقائي حسب سمة التطبيق',
    };
    void updateQvp(QvpReaderSettings next) => onQvpSettingsChanged?.call(next);
    Widget qvpSlider({
      required String title, required String description, required double value,
      required double min, required double max, required int divisions,
      required String suffix, required ValueChanged<double> onChanged,
    }) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
          Text('${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2)}$suffix'),
        ]),
        Slider(
          key: ValueKey('qvp-slider-$title'),
          value: value.clamp(min, max).toDouble(), min: min, max: max, divisions: divisions,
          onChanged: onQvpSettingsChanged == null ? null : onChanged,
        ),
        Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
      ]),
    );

    Widget themeOption({
      required ThemeMode mode,
      required String title,
      required String subtitle,
      required IconData icon,
    }) {
      final selected = themeMode == mode;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryContainer.withValues(alpha: .48)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Material(
          color: Colors.transparent,
          child: RadioListTile<ThemeMode>(
          value: mode,
          groupValue: themeMode,
          selected: selected,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          secondary: Icon(icon, color: selected ? colors.primary : colors.onSurfaceVariant),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          onChanged: (value) {
            if (value != null) {
              onThemeModeChanged(value);
              if (qvpSettings.pageAppearance != 'auto') {
                updateQvp(qvpSettings.copyWith(pageAppearance: 'auto'));
              }
            }
          },
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإعدادات'),
          centerTitle: false,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Text(
              'تخصيص تجربة القراءة',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: colors.outlineVariant.withValues(alpha: .65)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.auto_awesome_rounded, key: const ValueKey('quran-theme-ornament'), size: 40, color: colors.primary),
                        Text(
                          '١',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مظهر المصحف',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'مظهر المحرك: $pageAppearanceLabel',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Text(
                            resolvedMode,
                            key: ValueKey(isDark),
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.auto_awesome_rounded, color: colors.primary),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'مظهر التطبيق',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    themeOption(
                      mode: ThemeMode.system,
                      title: 'حسب إعدادات الجهاز',
                      subtitle: 'يتغير تلقائيًا مع مظهر النظام',
                      icon: Icons.brightness_auto_outlined,
                    ),
                    themeOption(
                      mode: ThemeMode.light,
                      title: 'الوضع الفاتح',
                      subtitle: 'ألوان فاتحة ومريحة للقراءة نهارًا',
                      icon: Icons.light_mode_outlined,
                    ),
                    themeOption(
                      mode: ThemeMode.dark,
                      title: 'الوضع الداكن',
                      subtitle: 'ألوان داكنة للقراءة في الإضاءة المنخفضة',
                      icon: Icons.dark_mode_outlined,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (isDark)
              Card(child: SwitchListTile(
                secondary: Icon(Icons.brightness_2_outlined, color: colors.primary),
                title: const Text('أسود OLED'),
                subtitle: const Text('خلفية سوداء خالصة للشاشات OLED عند تفعيل الوضع الداكن'),
                value: oledBlack,
                onChanged: onOledBlackChanged,
              )),
            const SizedBox(height: 18),
            Text('راحة العين والشاشة', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Card(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [Icon(Icons.thermostat_rounded, color: colors.primary), const SizedBox(width: 10), const Expanded(child: Text('دفء لون القراءة', style: TextStyle(fontWeight: FontWeight.w700))), Text('${(warmth * 100).round()}٪')]),
                Slider(value: warmth, min: 0, max: 1, divisions: 20, label: '${(warmth * 100).round()}٪', onChanged: onWarmthChanged),
                Row(children: [Icon(Icons.brightness_4_outlined, color: colors.primary), const SizedBox(width: 10), const Expanded(child: Text('تعتيم مساحة القراءة', style: TextStyle(fontWeight: FontWeight.w700))), Text('${(dim * 100).round()}٪')]),
                Slider(value: dim, min: 0, max: .35, divisions: 14, label: '${(dim / .35 * 100).round()}٪', onChanged: onDimChanged),
                Align(alignment: AlignmentDirectional.centerEnd, child: TextButton.icon(onPressed: () { onWarmthChanged(0); onDimChanged(0); }, icon: const Icon(Icons.restart_alt), label: const Text('إعادة الضبط'))),
              ]),
            )),
            const SizedBox(height: 18),
            Text(
              'إعدادات المصحف',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.menu_book_rounded, color: colors.primary),
                    title: const Text('مصحف حفص – المدينة المنورة'),
                    subtitle: const Text('رواية حفص عن عاصم • ٦٠٤ صفحات'),
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16, color: colors.outlineVariant),
                  ListTile(
                    leading: Icon(Icons.contrast_rounded, color: colors.primary),
                    title: const Text('ألوان صفحات المصحف'),
                    subtitle: Text(qvpSettings.pageAppearance == 'auto'
                        ? 'تلقائيًا مع مظهر التطبيق: $resolvedMode'
                        : 'مظهر مستقل: $pageAppearanceLabel • سمة التطبيق: $resolvedMode'),
                    trailing: Icon(Icons.sync_rounded, color: colors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('مظهر صفحة المصحف', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      key: const ValueKey('qvp-page-appearance'),
                      value: qvpSettings.pageAppearance,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'auto', child: Text('تلقائي حسب سمة التطبيق')),
                        DropdownMenuItem(value: 'light', child: Text('فاتح')),
                        DropdownMenuItem(value: 'dark', child: Text('داكن')),
                        DropdownMenuItem(value: 'paper', child: Text('ورقي')),
                      ],
                      onChanged: onQvpSettingsChanged == null ? null : (value) {
                        if (value == null) return;
                        updateQvp(qvpSettings.copyWith(pageAppearance: value));
                        if (value == 'dark') {
                          onThemeModeChanged(ThemeMode.dark);
                        } else if (value == 'light' || value == 'paper') {
                          onThemeModeChanged(ThemeMode.light);
                        }
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'اختيار مظهر الصفحة يضبط سمة التطبيق المتوافقة؛ واختيار سمة التطبيق يعيد هذا الخيار إلى تلقائي.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('محرك المصحف QVP', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Card(
              child: Column(children: [
                SwitchListTile.adaptive(
                  key: const ValueKey('qvp-tajweed-enabled'),
                  secondary: Icon(Icons.palette_outlined, color: colors.primary),
                  title: const Text('ألوان أحكام التجويد'),
                  subtitle: const Text('تُطبق عند توفر طبقة الحروف وملف التجويد المطابق'),
                  value: qvpSettings.tajweedEnabled,
                  onChanged: onQvpSettingsChanged == null ? null : (value) => updateQvp(qvpSettings.copyWith(tajweedEnabled: value)),
                ),
                ListTile(
                  key: const ValueKey('qvp-tajweed-legend'),
                  leading: Icon(Icons.info_outline_rounded, color: colors.primary),
                  title: const Text('دليل ألوان التجويد'),
                  subtitle: const Text('معاني الألوان وأسماء الأحكام من ملف دار المعرفة'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: onShowTajweedLegend,
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  key: const ValueKey('qvp-pan-zoom'),
                  secondary: Icon(Icons.zoom_in_rounded, color: colors.primary),
                  title: const Text('التكبير والتحريك'),
                  subtitle: const Text('السحب والتكبير بإصبعين والنقر المزدوج للملاءمة'),
                  value: qvpSettings.panZoomEnabled,
                  onChanged: onQvpSettingsChanged == null ? null : (value) => updateQvp(qvpSettings.copyWith(panZoomEnabled: value)),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  key: const ValueKey('qvp-fill-height'),
                  title: const Text('ملء الارتفاع المتاح'),
                  subtitle: const Text('لصفحات ٣–٦٠٤ فقط؛ الصفحتان ١ و٢ تحتفظان بتخطيطهما المطبوع'),
                  value: qvpSettings.fillHeight,
                  onChanged: onQvpSettingsChanged == null ? null : (value) => updateQvp(qvpSettings.copyWith(fillHeight: value)),
                ),
                const Divider(height: 1),

                SwitchListTile.adaptive(
                  key: const ValueKey('qvp-surah-frames'),
                  title: const Text('إطارات أسماء السور الأصلية'),
                  subtitle: const Text('إظهار الإطارات المضمنة في بيانات الصفحة المطبوعة'),
                  value: qvpSettings.surahHeaderFrames,
                  onChanged: onQvpSettingsChanged == null ? null : (value) => updateQvp(qvpSettings.copyWith(surahHeaderFrames: value)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.touch_app_outlined, color: colors.primary),
                  title: const Text('نمط التكبير'),
                  subtitle: const Text('المتدرج يحافظ على تخطيط الصفحة؛ المستمر يعيد توزيع الأسطر؛ المكبر يكبر الصفحة المطبوعة'),
                  trailing: DropdownButton<String>(
                    key: const ValueKey('qvp-zoom-mode'),
                    value: qvpSettings.zoomMode,
                    items: const [
                      DropdownMenuItem(value: 'stepped', child: Text('متدرج')),
                      DropdownMenuItem(value: 'continuous', child: Text('مستمر')),
                      DropdownMenuItem(value: 'magnify', child: Text('مكبر')),
                    ],
                    onChanged: onQvpSettingsChanged == null ? null : (value) {
                      if (value != null) updateQvp(qvpSettings.copyWith(zoomMode: value));
                    },
                  ),
                ),
                qvpSlider(
                  title: 'تباعد الأسطر', description: 'يضبط المسافة بين الأسطر دون تغيير ترتيب النص أو أشكال الحروف.',
                  value: qvpSettings.lineSpacing, min: 1, max: 1.5, divisions: 10, suffix: '×',
                  onChanged: (value) => updateQvp(qvpSettings.copyWith(lineSpacing: value)),
                ),
                qvpSlider(
                  title: 'الهامش الجانبي', description: 'مسافة داخل إطار عرض QVP؛ مساحة الهيدر والفوتر وأشرطة التحكم محمية ولا تتغير.',
                  value: qvpSettings.padSide, min: 0, max: 48, divisions: 12, suffix: ' px',
                  onChanged: (value) => updateQvp(qvpSettings.copyWith(padSide: value)),
                ),
                qvpSlider(
                  title: 'حد نسبة أبعاد الصفحة', description: 'صفر يعني بلا حد إضافي؛ القيم الأعلى تسمح بعرض أوسع نسبيًا.',
                  value: qvpSettings.maxAspectSlack, min: 0, max: 1.5, divisions: 15, suffix: '',
                  onChanged: (value) => updateQvp(qvpSettings.copyWith(maxAspectSlack: value)),
                ),
                qvpSlider(
                  title: 'أقصى تكبير', description: 'السقف الذي يمرره التطبيق إلى QVP عند استخدام نمط المكبر.',
                  value: qvpSettings.maxZoom, min: 1, max: 12, divisions: 22, suffix: '×',
                  onChanged: (value) => updateQvp(qvpSettings.copyWith(maxZoom: value)),
                ),
                qvpSlider(
                  title: 'مسافة التقاط اللمس', description: 'مدى التقاط الكلمة بوحدات صفحة QVP؛ الصفر يعني بلا حد، والقيم الأعلى تضع حدًا للمسافة.',
                  value: qvpSettings.hitMaxDistance, min: 0, max: 12, divisions: 12, suffix: '',
                  onChanged: (value) => updateQvp(qvpSettings.copyWith(hitMaxDistance: value)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text('ثوابت حماية المصحف', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    Text('عدد خطوط الشبكة يتبع بيانات الصفحة تلقائيًا. حجز أعلى وأسفل الصفحة ثابت للهيدر والفوتر وأشرطة التحكم. تحديد السحب المدمج معطل للحفاظ على الضغط المطوّل لتفاصيل الكلمة.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: onQvpSettingsChanged == null ? null : () => updateQvp(const QvpReaderSettings()),
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('إعادة إعدادات QVP الافتراضية'),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 18),
            Text(
              'معلومات التطبيق',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(Icons.info_outline_rounded, color: colors.primary),
                title: const Text('مصحف ممكن'),
                subtitle: const Text('محرك العرض Quran.ws QVP'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              [
                'تُستخدم زخارف QVO المرخّصة لمصحف حفص – المدينة المنورة ١٤٤١هـ.',
                if (ornamentAttribution != null && ornamentAttribution!.isNotEmpty)
                  'النسبة: $ornamentAttribution',
                'الترخيص لا يشمل الطباعة.',
              ].join(' • '),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class ReaderSearchSelection {
  const ReaderSearchSelection({required this.page, this.wordIndex});
  final int page;
  final int? wordIndex;
}

class ReaderSearchScreen extends StatefulWidget {
  const ReaderSearchScreen({super.key, this.currentPage, this.currentPageNumber = 1});
  final QvpPage? currentPage;
  final int currentPageNumber;

  @override
  State<ReaderSearchScreen> createState() => _ReaderSearchScreenState();
}

class _ReaderSearchScreenState extends State<ReaderSearchScreen> {
  final _controller = TextEditingController();
  List<Map<String, Object?>> _results = const [];
  bool _searching = false;
  String? _error;
  bool _searchCurrentPage = false;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    setState(() { _searching = true; _error = null; });
    try {
      final page = widget.currentPage;
      final List<Map<String, Object?>> results;
      if (_searchCurrentPage && page != null) {
        results = page.search(query, mode: 'includes').map((match) {
          final word = page.words[match.word];
          return <String, Object?>{
            'text': match.text,
            'page': widget.currentPageNumber,
            'ayah': '${word.surah}:${word.ayah}',
            'surah': word.surah,
            'wordIndex': match.word,
          };
        }).toList(growable: false);
      } else {
        results = await searchQuranText(query);
      }
      if (!mounted) return;
      setState(() { _results = results; _searching = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = error.toString(); _searching = false; });
    }
  }

  String _surahName(Map<String, Object?> item) {
    final surah = item['surah'];
    if (surah is int && surah > 0 && surah <= _surahNames.length) {
      return _surahNames[surah - 1];
    }
    final ayah = item['ayah']?.toString() ?? '';
    final index = ayah.indexOf(':');
    final number = index > 0 ? int.tryParse(ayah.substring(0, index)) : null;
    if (number != null && number > 0 && number <= _surahNames.length) {
      return _surahNames[number - 1];
    }
    return 'نتيجة البحث';
  }

  String _arabicDigits(String value) => value.replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => '٠١٢٣٤٥٦٧٨٩'[int.parse(match[0]!)],
  );

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          title: const Text('البحث في القرآن الكريم'),
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: colors.surface,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.currentPage != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16, top: 2),
                  child: TextButton.icon(
                    onPressed: () => setState(() {
                      _searchCurrentPage = !_searchCurrentPage;
                      _results = const [];
                      _error = null;
                    }),
                    icon: Icon(_searchCurrentPage ? Icons.menu_book : Icons.auto_stories),
                    label: Text(_searchCurrentPage ? 'بحث في الصفحة الحالية' : 'بحث في كامل المصحف'),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: SearchBar(
                controller: _controller,
                hintText: 'ابحث في آيات القرآن',
                leading: Icon(Icons.search_rounded, color: colors.primary),
                trailing: [
                  IconButton(
                    tooltip: 'بحث',
                    onPressed: _search,
                    icon: Icon(Icons.arrow_forward_rounded, color: colors.primary),
                  ),
                ],
                elevation: const WidgetStatePropertyAll(0),
                backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerLow),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colors.outlineVariant.withValues(alpha: .55)),
                )),
                onSubmitted: (_) => _search(),
              ),
            ),
            if (_searching) const LinearProgressIndicator(minHeight: 2),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(18),
                child: Text('تعذر إكمال البحث: $_error', style: textTheme.bodyMedium),
              ),
            if (!_searching && _results.isEmpty && _error == null)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Text(
                      'اكتب كلمة أو عبارة للبحث في النص القرآني المحلي.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            if (_results.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 7, 18, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('الآيات (${_arabicDigits(_results.length.toString())})',
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        )),
                    ),
                    Text(_searchCurrentPage
                      ? 'الصفحة ${_arabicDigits(widget.currentPageNumber.toString())}'
                      : 'نتائج البحث',
                      style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
                  itemCount: _results.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.outlineVariant.withValues(alpha: .22),
                  ),
                  itemBuilder: (context, index) {
                    final item = _results[index];
                    final page = item['page'] as int;
                    final ayah = item['ayah'] as String?;
                    final surahName = _surahName(item);
                    final ayahNumber = ayah != null && ayah.contains(':')
                      ? ayah.split(':').last : ayah ?? '';
                    return InkWell(
                      onTap: () => Navigator.pop(context, ReaderSearchSelection(
                        page: page,
                        wordIndex: item['wordIndex'] as int?,
                      )),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 17, 22, 19),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text('$surahName: ${_arabicDigits(ayahNumber)}',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: colors.onSurface,
                                      fontWeight: FontWeight.w800,
                                    )),
                                ),
                                Text(_arabicDigits(page.toString()),
                                  style: textTheme.titleSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  )),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item['text'] as String,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: textTheme.titleLarge?.copyWith(
                                height: 1.85,
                                fontWeight: FontWeight.w500,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ReaderTodaySheet extends StatelessWidget {
  const ReaderTodaySheet({super.key, required this.currentPage, required this.onContinue});
  final int currentPage;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('ورد اليوم', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(date, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.menu_book_outlined)),
            title: const Text('متابعة القراءة'),
            subtitle: Text('آخر صفحة مفتوحة: $currentPage من 604'),
            trailing: const Icon(Icons.chevron_left),
            onTap: onContinue,
          )),
          const SizedBox(height: 8),
          const Text('يمكنك متابعة وردك من موضع القراءة الحالي. لا تُعرض إحصاءات أو أهداف غير مسجلة.'),
        ]),
      )),
    );
  }
}

class ReaderNavigationPanel extends StatelessWidget {
  const ReaderNavigationPanel({
    super.key,
    required this.currentPage,
    required this.onSelectPage,
    required this.onAction,
  });
  final int currentPage;
  final ValueChanged<int> onSelectPage;
  final ValueChanged<int> onAction;

  static const _panelActions = <(IconData, String)>[
    (Icons.sticky_note_2_outlined, 'الملاحظات'),
    (Icons.star_outline_rounded, 'مميزة بنجمة'),
    (Icons.bookmark_border_rounded, 'الفواصل'),
    (Icons.check_circle_outline_rounded, 'الختمة'),
    (Icons.format_list_bulleted_rounded, 'السور'),
  ];

  static const _juzStartPages = <int>[
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  void _select(BuildContext context, int page) {
    Navigator.pop(context);
    onSelectPage(page);
  }

  Future<void> _openPagePicker(BuildContext context) async {
    final selected = await showDialog<int>(
      context: context,
      builder: (_) => _PageJumpDialog(initialPage: currentPage),
    );
    if (selected != null && context.mounted) _select(context, selected);
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: SafeArea(child: Material(
      color: Theme.of(context).colorScheme.surface,
      child: SizedBox(
        width: (MediaQuery.sizeOf(context).width.clamp(0, 440) * .92).toDouble(),
        child: DefaultTabController(
          length: 3,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
              child: Row(children: [
                Icon(Icons.menu_book, color: Theme.of(context).colorScheme.primary, size: 30),
                const SizedBox(width: 12),
                Text('الفهرس', style: Theme.of(context).textTheme.headlineSmall),
              ]),
            ),
            TabBar(
              labelColor: Theme.of(context).colorScheme.primary,
              tabs: const [Tab(text: 'السور'), Tab(text: 'الأجزاء'), Tab(text: 'الصفحات')],
            ),
            Expanded(child: TabBarView(children: [
              ListView.builder(
                itemCount: _surahNames.length,
                itemBuilder: (context, index) {
                  final number = index + 1;
                  return ListTile(
                    leading: CircleAvatar(child: Text('$number')),
                    title: Text(_surahNames[index]),
                    subtitle: Text('السورة $number'),
                    onTap: () async {
                      final page = await quranSurahFirstPage(number);
                      if (!context.mounted) return;
                      if (page != null) _select(context, page);
                    },
                  );
                },
              ),
              ListView.builder(
                itemCount: _juzStartPages.length,
                itemBuilder: (context, index) {
                  final page = _juzStartPages[index];
                  final selected = currentPage == page;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: selected ? Theme.of(context).colorScheme.primary : null,
                      foregroundColor: selected ? Colors.white : null,
                      child: Text('${index + 1}'),
                    ),
                    title: Text('الجزء ${_arabicNumber(index + 1)}'),
                    subtitle: Text('يبدأ من الصفحة $page'),
                    trailing: selected ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary) : null,
                    onTap: () => _select(context, page),
                  );
                },
              ),
              ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: const Text('موضع القراءة الحالي'),
                      subtitle: Text('الصفحة ${_arabicNumber(currentPage)} من ٦٠٤'),
                      trailing: const Icon(Icons.check_circle_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _openPagePicker(context),
                    icon: const Icon(Icons.find_in_page_outlined),
                    label: const Text('إدخال رقم الصفحة'),
                  ),
                  const SizedBox(height: 12),
                  Text('انتقال سريع', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final page in [1, 100, 200, 300, 400, 500, 604])
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(child: Text(_arabicNumber(page))),
                      title: Text('الصفحة ${_arabicNumber(page)}'),
                      trailing: currentPage == page
                          ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                          : null,
                      onTap: () => _select(context, page),
                    ),
                ],
              ),
            ])),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 2.25,
                children: [
                  for (var index = 0; index < _panelActions.length; index++)
                    Builder(
                      builder: (actionContext) => _NavigationPanelAction(
                        icon: _panelActions[index].$1,
                        label: _panelActions[index].$2,
                        onTap: () {
                          if (index == 4) {
                            DefaultTabController.of(actionContext).animateTo(0);
                          } else {
                            onAction(index);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ]),
        ),
      ),
    )),
  );
}

String _arabicNumber(int value) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return value.toString().split('').map((digit) => digits[int.parse(digit)]).join();
}



int? _parseMushafPage(String value) {
  final normalized = value.trim().replaceAllMapped(
    RegExp('[٠-٩]'),
    (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) - 0x660 + 0x30),
  );
  final page = int.tryParse(normalized);
  if (page == null || page < 1 || page > 604) return null;
  return page;
}

class _PageJumpDialog extends StatefulWidget {
  const _PageJumpDialog({required this.initialPage});

  final int initialPage;

  @override
  State<_PageJumpDialog> createState() => _PageJumpDialogState();
}

class _PageJumpDialogState extends State<_PageJumpDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialPage}');
  }

  void _submit() {
    final page = _parseMushafPage(_controller.text);
    if (page == null) {
      setState(() => _error = 'رقم الصفحة يجب أن يكون بين ١ و٦٠٤');
      return;
    }
    Navigator.pop(context, page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('الانتقال إلى صفحة'),
          content: TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: 'رقم الصفحة',
              helperText: 'أدخل رقمًا من ١ إلى ٦٠٤',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: _submit,
              child: const Text('انتقال'),
            ),
          ],
        ),
      );
}
class ReaderPageHeader extends StatelessWidget {
  const ReaderPageHeader({
    super.key,
    required this.surahName,
    required this.juzNumber,
  });

  final String surahName;
  final int juzNumber;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.transparent, width: 0)),
        ),
        child: SizedBox(
          height: 42,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  key: const ValueKey('reader-header-juz'),
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'الجزء ${_arabicNumber(juzNumber)}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.rtl,
                    children: [
                      Flexible(
                        child: Text(
                          'سورة $surahName',
                          key: const ValueKey('reader-header-surah'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.left,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: .1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Icon(Icons.menu_book_rounded, size: 17, color: colors.primary),
                    ],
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

class ReaderPageFooter extends StatelessWidget {
  const ReaderPageFooter({
    super.key,
    required this.pageNumber,
    required this.divisions,
  });

  final int pageNumber;
  final List<QvpDivision> divisions;

  String _divisionLabel(QvpDivision division) {
    final number = _arabicNumber(division.number);
    return switch (division.division) {
      'juz' => 'الجزء $number',
      'hizb' => 'الحزب $number',
      'nisf' => 'نصف الحزب $number',
      'rubuAlHizb' => 'ربع الحزب $number',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final labels = divisions
        .map(_divisionLabel)
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.transparent,
              width: 0,
            ),
          ),
        ),
        child: SizedBox(
          height: 42,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: SizedBox(
              width: double.infinity,
              child: Align(
                key: const ValueKey('reader-footer-content'),
                alignment: pageNumber.isOdd
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_stories_outlined, size: 16, color: colors.primary),
                        const SizedBox(width: 7),
                        Text(
                          'الصفحة ${_arabicNumber(pageNumber)}',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    for (final label in labels)
                      Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class _NavigationPanelAction extends StatelessWidget {
  const _NavigationPanelAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 21),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      );
}

class ReaderLibraryScreen extends StatefulWidget {
  const ReaderLibraryScreen({
    super.key,
    required this.kind,
    required this.onSelectPage,
  });

  final ReaderLibraryKind kind;
  final ValueChanged<int> onSelectPage;

  @override
  State<ReaderLibraryScreen> createState() => _ReaderLibraryScreenState();
}

class _ReaderLibraryScreenState extends State<ReaderLibraryScreen> {
  late Future<List<ReaderLibraryEntry>> _entries;

  String get _title => switch (widget.kind) {
        ReaderLibraryKind.favorite => 'الآيات المفضلة',
        ReaderLibraryKind.bookmark => 'الفواصل المرجعية',
        ReaderLibraryKind.note => 'ملاحظاتي',
      };

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _entries = ReaderLibraryStore.entries(kind: widget.kind);
  }

  Future<void> _editNote(ReaderLibraryEntry entry) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => ReaderNoteDialog(
        title: 'تعديل الملاحظة',
        saveLabel: 'حفظ',
        initialValue: entry.note,
      ),
    );
    if (result == null || result.trim().isEmpty) return;
    await ReaderLibraryStore.save(ReaderLibraryEntry(
      id: entry.id,
      kind: entry.kind,
      surah: entry.surah,
      ayah: entry.ayah,
      page: entry.page,
      text: entry.text,
      note: result.trim(),
      createdAt: DateTime.now(),
    ));
    if (!mounted) return;
    setState(_reload);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تحديث الملاحظة')),
    );
  }

  Future<void> _remove(ReaderLibraryEntry entry) async {
    await ReaderLibraryStore.remove(entry.id);
    if (!mounted) return;
    setState(_reload);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حذف العنصر من مكتبتك')),
    );
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: Text(_title)),
          body: FutureBuilder<List<ReaderLibraryEntry>>(
            future: _entries,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('تعذر تحميل مكتبة القراءة المحلية'));
              }
              final entries = snapshot.data ?? const <ReaderLibraryEntry>[];
              if (entries.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.kind == ReaderLibraryKind.favorite
                              ? Icons.star_border_rounded
                              : widget.kind == ReaderLibraryKind.bookmark
                                  ? Icons.bookmark_border_rounded
                                  : Icons.sticky_note_2_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text('لا توجد عناصر محفوظة بعد',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 6),
                        const Text(
                          'يمكنك إضافة آية إلى هذه القائمة من نافذة تفاصيل الآية أثناء القراءة.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: entries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return Card(
                    child: ListTile(
                      title: Text(
                        entry.text.isEmpty ? 'السورة ${entry.surah} • الآية ${entry.ayah}' : entry.text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 5),
                          Text('السورة ${entry.surah} • الآية ${entry.ayah} • الصفحة ${entry.page}'),
                          if (entry.note.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(entry.note, maxLines: 3, overflow: TextOverflow.ellipsis),
                          ],
                        ],
                      ),
                      isThreeLine: entry.note.isNotEmpty,
                      onTap: () {
                        Navigator.pop(context);
                        widget.onSelectPage(entry.page);
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (entry.kind == ReaderLibraryKind.note)
                            IconButton(
                              tooltip: 'تعديل الملاحظة',
                              onPressed: () => _editNote(entry),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                          IconButton(
                            tooltip: 'حذف',
                            onPressed: () => _remove(entry),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      );
}


class ReaderNoteDialog extends StatefulWidget {
  const ReaderNoteDialog({
    super.key,
    required this.title,
    required this.saveLabel,
    this.initialValue = '',
  });

  final String title;
  final String saveLabel;
  final String initialValue;

  @override
  State<ReaderNoteDialog> createState() => _ReaderNoteDialogState();
}

class _ReaderNoteDialogState extends State<ReaderNoteDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(widget.title),
          content: TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'اكتب ملاحظتك الخاصة...',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: _save,
              child: Text(widget.saveLabel),
            ),
          ],
        ),
      );
}

class ReaderMemorizationSheet extends StatelessWidget {
  const ReaderMemorizationSheet({
    super.key,
    required this.hasSelectedAyah,
    required this.revealEnabled,
    required this.revealPosition,
    required this.revealStepCount,
    required this.maskedWords,
    required this.hiddenWords,
    this.maskMode = 'hide',
    this.onMaskModeChanged,
    required this.onMaskSelectedAyah,
    required this.onMaskPage,
    required this.onRevealNext,
    required this.onHideBack,
    required this.onClearMask,
    required this.onToggleReveal,
    required this.onRevealPositionChanged,
  });

  final bool hasSelectedAyah;
  final bool revealEnabled;
  final int revealPosition;
  final int revealStepCount;
  final int maskedWords;
  final int hiddenWords;
  final String maskMode;
  final ValueChanged<String>? onMaskModeChanged;
  final VoidCallback onMaskSelectedAyah;
  final VoidCallback onMaskPage;
  final VoidCallback onRevealNext;
  final VoidCallback onHideBack;
  final VoidCallback onClearMask;
  final VoidCallback onToggleReveal;
  final ValueChanged<double> onRevealPositionChanged;

  @override
  Widget build(BuildContext context) {
    final maxPosition = revealStepCount > 1 ? revealStepCount - 1 : 1;
    final position = revealPosition.clamp(0, maxPosition).toDouble();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'التدريب على الحفظ',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'استخدم الإخفاء التدريجي لاختبار الحفظ دون تغيير نص المصحف.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('طريقة الإخفاء'),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: maskMode,
                    items: const [
                      DropdownMenuItem(value: 'hide', child: Text('إخفاء')),
                      DropdownMenuItem(value: 'block', child: Text('حجب')),
                    ],
                    onChanged: onMaskModeChanged == null
                        ? null
                        : (value) {
                            if (value != null) onMaskModeChanged!(value);
                          },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: hasSelectedAyah ? onMaskSelectedAyah : null,
                    icon: const Icon(Icons.visibility_off_outlined),
                    label: const Text('إخفاء الآية المحددة'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onMaskPage,
                    icon: const Icon(Icons.layers_clear_outlined),
                    label: const Text('إخفاء الصفحة'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onRevealNext,
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('كشف الكلمة التالية'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onHideBack,
                    icon: const Icon(Icons.undo_rounded),
                    label: const Text('إخفاء الكلمة السابقة'),
                  ),
                  TextButton.icon(
                    onPressed: onClearMask,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('إلغاء الإخفاء'),
                  ),
                ],
              ),
              if (maskedWords > 0) ...[
                const SizedBox(height: 8),
                Text('$hiddenWords من $maskedWords كلمة مخفية'),
              ],
              const Divider(height: 28),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('التدريب على الصفحة'),
                subtitle: const Text('إظهار نافذة صغيرة من الكلمات مع تعتيم بقية الصفحة'),
                value: revealEnabled,
                onChanged: (_) => onToggleReveal(),
              ),
              Row(
                children: [
                  const Text('التقدم'),
                  Expanded(
                    child: Slider(
                      min: 0,
                      max: maxPosition.toDouble(),
                      divisions: revealStepCount > 1 ? revealStepCount - 1 : null,
                      value: position,
                      onChanged: revealEnabled && revealStepCount > 1
                          ? onRevealPositionChanged
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: 58,
                    child: Text(
                      revealEnabled && revealStepCount > 0
                          ? '${revealPosition + 1}/${revealStepCount}'
                          : '—',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
