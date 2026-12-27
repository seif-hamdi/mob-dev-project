import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme.dart';
import '../../data/analysis_service.dart';
import '../../data/models.dart';
import '../../data/recording_file.dart' if (dart.library.js_interop) '../../data/recording_file_web.dart';
import '../../providers.dart';
import '../../widgets/cassette.dart';
import '../../widgets/common.dart';
import '../recording/recording_screen.dart';

Future<void> showImportSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      // Both the empty-state button and the floating + must cover the tab bar.
      useRootNavigator: true,
      isScrollControlled: true,
      enableDrag: false,
      useSafeArea: true,
      backgroundColor: RemboColors.of(context).bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const ImportSheet(),
    );

/// Step 1: audio or transcript. Step 2: name + cassette colour, then go.
class ImportSheet extends ConsumerStatefulWidget {
  const ImportSheet({super.key});
  @override
  ConsumerState<ImportSheet> createState() => _ImportSheetState();
}

class _ImportSheetState extends ConsumerState<ImportSheet> {
  PlatformFile? _file;
  String? _recording;
  bool _submitting = false;
  bool _confirming = false;
  String? _pasted; // text typed or pasted instead of a file
  String _suggested = ''; // the name proposed from the file name; unchanged = let the server title it
  int _bytes = 0;
  ImportKind? _kind;
  Cassette _cassette = Cassette.graphite;
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Asks for text to paste: notes typed by hand, or a transcript copied from another app.
  Future<void> _paste() async {
    final c = RemboColors.of(context);
    final ctl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.bg,
        title: Text('Paste the transcript', style: archivo(19, weight: 650)),
        content: TextField(
          controller: ctl,
          autofocus: true,
          minLines: 6,
          maxLines: 12,
          keyboardType: TextInputType.multiline,
          decoration: const InputDecoration(hintText: 'Paste or type what was said…'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Use this text')),
        ],
      ),
    );
    ctl.dispose();
    if (text == null || text.trim().isEmpty || !mounted) return;
    setState(() {
      _pasted = text.trim();
      _file = null;
      _bytes = _pasted!.length;
      _kind = ImportKind.transcript;
      _suggested = 'Pasted notes';
      _name.text = _suggested;
    });
  }

  Future<void> _pick(ImportKind kind) async {
    final res = await FilePicker.pickFiles(
      type: kind == ImportKind.audio ? FileType.audio : FileType.custom,
      allowedExtensions: kind == ImportKind.audio ? null : ['txt', 'md', 'srt', 'vtt'],
    );
    if (res.isEmpty) return; // the person cancelled
    final f = res.first;
    final size = f.lengthSync() ?? await f.length() ?? 0;
    if (!mounted) return;
    setState(() {
      _file = f;
      _pasted = null;
      _bytes = size;
      _kind = kind;
      _suggested = f.name.replaceFirst(RegExp(r'\.[^.]+$'), '').replaceAll(RegExp(r'[_-]+'), ' ');
      _name.text = _suggested;
    });
  }

  Future<void> _record() async {
    final path = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const RecordingScreen(), fullscreenDialog: true),
    );
    if (path == null) return;
    if (!mounted) {
      await discardRecording(path);
      return;
    }
    setState(() {
      _recording = path;
      _kind = ImportKind.audio;
      _suggested = 'Recorded meeting';
      _name.text = _suggested;
    });
  }

  Future<void> _leave({required bool close}) async {
    if (_submitting || _confirming) return;
    final recording = _recording;
    if (recording != null) {
      _confirming = true;
      final discard = await confirmDiscard(context);
      _confirming = false;
      if (!mounted || !discard) return;
      await discardRecording(recording);
      if (!mounted) return;
    }
    if (close) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _recording = null;
        _file = null;
        _pasted = null;
      });
    }
  }

  Future<void> _start() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await _submit();
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save the meeting. Try again.')));
    }
  }

  Future<void> _submit() async {
    final f = _file;
    final recording = _recording;
    final path = recording ?? (f == null || kIsWeb ? '' : await _localPath(f));
    final recordingName = kIsWeb ? 'recording.webm' : 'recording.m4a';
    if (!mounted) return;
    final id = await ref.read(meetingActionsProvider).startImport(ImportRequest(
          kind: _kind!,
          path: path,
          fileName: recording != null ? recordingName : f?.name ?? 'pasted.txt',
          readFileBytes: !kIsWeb ? null : recording != null ? () => readRecording(recording) : f?.readAsBytes,
          text: _pasted,
          autoTitle: _name.text.trim() == _suggested,
          name: _name.text.trim().isEmpty ? 'Untitled meeting' : _name.text.trim(),
          cassette: _cassette,
          sizeBytes: recording == null ? _bytes : null,
          targetLanguage: ref.read(targetLanguageProvider).isEmpty ? null : ref.read(targetLanguageProvider),
        ));
    if (!mounted) return;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go('/processing/$id');
  }

  /// Android may hand us a `content://` address instead of a file path.
  /// In that case copy the bytes into the app's own folder so the rest of the
  /// app (playback, upload) can work with a plain path.
  Future<String> _localPath(PlatformFile f) async {
    if (f.path != null) return f.path!;
    final dir = await getApplicationDocumentsDirectory();
    final out = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}_${f.name}');
    final sink = out.openWrite();
    await sink.addStream(f.readAsByteStream());
    await sink.close();
    return out.path;
  }

  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    final picking = _file == null && _pasted == null && _recording == null;
    final needsServer = _recording != null && ref.watch(serverUrlProvider).isEmpty;
    return PopScope(
      canPop: _recording == null && !_submitting,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _leave(close: true);
      },
      child: _sheet(context, c, picking, needsServer),
    );
  }

  Widget _sheet(BuildContext context, RemboColors c, bool picking, bool needsServer) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 10, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  width: 38, height: 5, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(9))),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: Text(picking ? 'Import a meeting' : 'Check the details',
                    style: archivo(23, weight: 680, letterSpacing: -.5)),
              ),
              RoundButton(icon: Icons.close_rounded, label: 'Close', onTap: () => _leave(close: true)),
            ]),
            if (picking) ...[
              const SizedBox(height: 10),
              if (kIsWeb || defaultTargetPlatform == TargetPlatform.android)
                _Option(Icons.mic_rounded, 'Record a meeting', 'Use your microphone', _record),
              _Option(Icons.graphic_eq_rounded, 'Import audio', 'MP3, M4A or WAV', () => _pick(ImportKind.audio)),
              _Option(Icons.notes_rounded, 'Transcript file', 'TXT, MD, SRT or VTT', () => _pick(ImportKind.transcript)),
              _Option(Icons.content_paste_rounded, 'Paste text', 'Type or paste the transcript', _paste),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 18, 4, 4),
                child: Column(children: [_ServerLine(), _LanguageLine()]),
              ),
            ] else ...[
              const SizedBox(height: 10),
              RemboCard(
                padding: const EdgeInsets.all(12),
                radius: 12,
                child: Row(children: [
                  _IconBox(_kind == ImportKind.audio ? Icons.graphic_eq_rounded : Icons.notes_rounded),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_recording != null ? 'Your recording' : _file?.name ?? 'Pasted text',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: archivo(16, weight: 620)),
                      Text(_recording != null ? (kIsWeb ? 'In this tab' : 'On this device')
                          : _pasted != null ? '${_pasted!.length} characters' : _size(_bytes),
                          style: archivo(14.5, color: c.ink2)),
                    ]),
                  ),
                  TapScale(
                    onTap: () => _leave(close: false),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_recording != null ? 'Discard' : 'Change', style: archivo(14.5, weight: 600, color: c.ink2)),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              Text('Meeting name', style: archivo(14.5, weight: 600)),
              const SizedBox(height: 8),
              TextField(
                controller: _name,
                style: archivo(16),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: c.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.ink)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.accent, width: 2)),
                ),
              ),
              const SizedBox(height: 18),
              Text('Cassette colour', style: archivo(14.5, weight: 600)),
              const SizedBox(height: 8),
              Row(children: [
                for (final k in Cassette.values)
                  Expanded(
                    child: Semantics(
                      selected: k == _cassette,
                      button: true,
                      label: k.name,
                      child: GestureDetector(
                        onTap: () => setState(() => _cassette = k),
                        child: Container(
                          margin: const EdgeInsets.only(right: 9),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: k == _cassette ? c.ink : const Color(0x00000000), width: 2),
                          ),
                          child: CassetteView(k, shadow: false),
                        ),
                      ),
                    ),
                  ),
              ]),
              if (_recording != null) ...[
                const SizedBox(height: 12),
                _LanguageLine(),
                _ServerLine(),
                if (needsServer) const Text('Connect to a server to transcribe this recording.'),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                label: _kind == ImportKind.audio ? 'Transcribe and summarise' : 'Summarise',
                onTap: _submitting || needsServer ? null : _start,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _size(int bytes) => bytes > 1 << 20
      ? '${(bytes / (1 << 20)).toStringAsFixed(1)} MB'
      : '${(bytes / 1024).ceil()} KB';
}

class _IconBox extends StatelessWidget {
  const _IconBox(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: c.hair)),
      child: Icon(icon, color: c.ink, size: 22),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.icon, this.title, this.sub, this.onTap);
  final IconData icon;
  final String title, sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = RemboColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TapScale(
        onTap: onTap,
        semanticLabel: title,
        child: RemboCard(
          radius: 12,
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _IconBox(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: archivo(17, weight: 620)),
                Text(sub, style: archivo(14.5, color: c.ink2)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: c.ink2),
          ]),
        ),
      ),
    );
  }
}

/// "Server: ... Change" under the import options. The address is saved on the
/// phone; empty = demo mode.
class _LanguageLine extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    final code = ref.watch(targetLanguageProvider);
    final name = targetLanguages.firstWhere((l) => l.$1 == code, orElse: () => targetLanguages.first).$2;
    return Row(children: [
      Expanded(child: Text('Results in: $name', style: archivo(14.5, color: c.ink2))),
      TapScale(
        onTap: () async {
          final picked = await showDialog<String>(
            context: context,
            builder: (ctx) => SimpleDialog(
              backgroundColor: c.bg,
              title: Text('Language of the results', style: archivo(19, weight: 650)),
              children: [
                for (final l in targetLanguages)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(ctx, l.$1),
                    child: Text(l.$2, style: archivo(16, weight: l.$1 == code ? 650 : 400)),
                  ),
              ],
            ),
          );
          if (picked != null) await ref.read(targetLanguageProvider.notifier).set(picked);
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text('Change', style: archivo(14.5, weight: 600, color: c.accent)),
        ),
      ),
    ]);
  }
}

class _ServerLine extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = RemboColors.of(context);
    final url = ref.watch(serverUrlProvider);
    return Row(children: [
      Expanded(
        child: Text(
          url.isEmpty ? 'Demo mode: results are made up, nothing is uploaded.' : 'Server: $url',
          style: archivo(14.5, color: c.ink2),
        ),
      ),
      TapScale(
        onTap: () => _edit(context, ref, url),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(url.isEmpty ? 'Connect' : 'Change', style: archivo(14.5, weight: 600, color: c.accent)),
        ),
      ),
    ]);
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, String current) async {
    final c = RemboColors.of(context);
    final ctl = TextEditingController(text: current);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.bg,
        title: Text('Server address', style: archivo(19, weight: 650)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Where the Rembo server runs, for example http://192.168.1.20:8000. On the Android emulator use http://10.0.2.2:8000. Leave empty for demo mode.',
              style: archivo(14, color: c.ink2)),
          const SizedBox(height: 12),
          TextField(
            controller: ctl,
            autofocus: true,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(hintText: 'http://…'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Save')),
        ],
      ),
    );
    if (result != null) await ref.read(serverUrlProvider.notifier).set(result);
  }
}
