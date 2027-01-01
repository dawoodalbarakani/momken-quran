import 'package:flutter/material.dart';

class ReaderCopyActions extends StatelessWidget {
  const ReaderCopyActions({
    super.key,
    required this.onCopyWord,
    required this.onCopyAyah,
  });

  final VoidCallback onCopyWord;
  final VoidCallback onCopyAyah;

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: onCopyWord,
            icon: const Icon(Icons.copy_rounded),
            label: const Text('نسخ الكلمة'),
          ),
          OutlinedButton.icon(
            onPressed: onCopyAyah,
            icon: const Icon(Icons.content_copy_rounded),
            label: const Text('نسخ الآية'),
          ),
        ],
      );
}
