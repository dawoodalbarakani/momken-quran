import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

/// A lightweight surah player backed by the public MP3Quran v4 catalogue.
/// This first playback milestone intentionally does not claim verse sync.
class ReaderAudioSheet extends StatefulWidget {
  const ReaderAudioSheet({
    super.key,
    required this.surah,
    required this.surahName,
  });

  final int surah;
  final String surahName;

  @override
  State<ReaderAudioSheet> createState() => _ReaderAudioSheetState();
}

class _ReaderAudioSheetState extends State<ReaderAudioSheet> {
  static const _api = 'https://api.mp3quran.net/v4';
  static const _recitationCode = 'mahmoud-husary/r1';
  static const _reciterName = 'محمود خليل الحصري';
  final AudioPlayer _player = AudioPlayer();
  bool _loading = false;
  String? _error;
  String? _audioUrl;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadAndPlay() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uri = Uri.parse(
        '$_api/recitations/$_recitationCode/surahs/${widget.surah}',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception(
          response.statusCode == 404
              ? 'لا يتوفر تسجيل لهذه السورة بهذا القارئ.'
              : 'تعذر جلب رابط التلاوة (HTTP ${response.statusCode}).',
        );
      }
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final data = payload['data'] as Map<String, dynamic>?;
      final files = data?['files'] as Map<String, dynamic>?;
      final original = files?['original'] as Map<String, dynamic>?;
      final url = original?['url'] as String?;
      if (url == null || url.isEmpty) {
        throw const FormatException('لم يُرجع مصدر التلاوة رابطًا صوتيًا.');
      }
      final parsed = Uri.tryParse(url);
      if (parsed == null ||
          parsed.scheme != 'https' ||
          parsed.host != 'cdn.mp3quran.net') {
        throw const FormatException('رابط التلاوة غير صالح.');
      }
      _audioUrl = url;
      await _player.setUrl(url);
      unawaited(_player.play());
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _time(Duration? value) {
    if (value == null) return '--:--';
    final seconds = value.inSeconds;
    return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تلاوة سورة ${widget.surahName}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '$_reciterName • حفص عن عاصم • مرتّل',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 18),
              StreamBuilder<PlayerState>(
                stream: _player.playerStateStream,
                builder: (context, snapshot) {
                  final state = snapshot.data;
                  final processing = state?.processingState;
                  final busy = _loading ||
                      processing == ProcessingState.loading ||
                      processing == ProcessingState.buffering;
                  final playing = state?.playing ?? false;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'إيقاف',
                        onPressed: _audioUrl == null
                            ? null
                            : () => _player.stop(),
                        icon: const Icon(Icons.stop_circle_outlined),
                        iconSize: 34,
                      ),
                      const SizedBox(width: 18),
                      FilledButton(
                        onPressed: busy
                            ? null
                            : () async {
                                if (_audioUrl == null ||
                                    processing == ProcessingState.completed) {
                                  await _loadAndPlay();
                                } else if (playing) {
                                  await _player.pause();
                                } else {
                                  await _player.play();
                                }
                              },
                        child: busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                playing ? Icons.pause : Icons.play_arrow,
                                size: 30,
                              ),
                      ),
                    ],
                  );
                },
              ),
              StreamBuilder<Duration?>(
                stream: _player.durationStream,
                builder: (context, durationSnapshot) {
                  final duration = durationSnapshot.data;
                  return StreamBuilder<Duration>(
                    stream: _player.positionStream,
                    builder: (context, positionSnapshot) {
                      final position = positionSnapshot.data ?? Duration.zero;
                      final maxMs = duration?.inMilliseconds ?? 0;
                      final value = maxMs == 0
                          ? 0.0
                          : position.inMilliseconds
                              .clamp(0, maxMs)
                              .toDouble();
                      return Column(
                        children: [
                          Slider(
                            value: value,
                            max: maxMs > 0 ? maxMs.toDouble() : 1,
                            onChanged: maxMs == 0
                                ? null
                                : (next) => _player.seek(
                                      Duration(milliseconds: next.round()),
                                    ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_time(duration)),
                              Text(_time(position)),
                            ],
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'يتم بث الصوت من خوادم MP3Quran؛ يلزم اتصال بالإنترنت. اختيار القارئ والتكرار ومزامنة الآيات مراحل لاحقة.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
