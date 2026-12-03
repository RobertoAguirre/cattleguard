import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/api_service.dart';
import '../theme/cattleguard_theme.dart';
import '../widgets/language_toggle.dart';

class ScanResultScreen extends StatelessWidget {
  final Map<String, dynamic> scan;

  const ScanResultScreen({super.key, required this.scan});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final combined = scan['aiResults']?['combined'] as Map<String, dynamic>?;
    final summary = combined?['summary'] as Map<String, dynamic>?;
    final status = summary?['status'] ?? 'healthy';
    final headline = summary?['headline'] as String? ?? summary?['statusLabel'] as String? ?? '—';
    final statusLabel = summary?['statusLabel'] as String? ?? '';
    final message = summary?['message'] as String? ?? '';
    final actions = (summary?['actions'] as List<dynamic>? ?? []).cast<String>();
    final diagnosticoGeneral = summary?['diagnosticoGeneral'] as String?;
    final diagnoses = (summary?['diagnoses'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .where((d) => d['type'] != 'healthy')
        .toList();
    final confidencePercent = summary?['confidencePercent'] ?? '—';
    final modelsAgree = summary?['modelsAgree'] as bool? ?? false;

    final statusColor = _colorForStatus(status);
    final rgbUrl = scan['images']?['rgb'] as String?;
    final wounds = combined?['wounds'] as List<dynamic>? ?? [];
    final imageDimensions = combined?['imageDimensions'] as Map<String, dynamic>?;
    final imgW = (imageDimensions?['width'] as num?)?.toDouble() ?? 640.0;
    final imgH = (imageDimensions?['height'] as num?)?.toDouble() ?? 640.0;
    final qualityIssues = (combined?['quality']?['issues'] as List<dynamic>? ?? []).cast<String>();
    final scanId = scan['_id'] as String?;
    final review = scan['review'] as Map<String, dynamic>?;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.resultTitle),
        actions: const [LanguageToggle(compact: true)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rgbUrl != null && rgbUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 360,
                  width: double.infinity,
                  child: _ImageWithOverlays(
                    imageUrl: rgbUrl,
                    wounds: wounds,
                    imageWidth: imgW,
                    imageHeight: imgH,
                    labelFor: s.woundLabel,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            // Titular: qué significa el resultado
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withValues(alpha: 0.5), width: 2),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_iconForStatus(status), size: 40, color: statusColor),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headline,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: CG.ink,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        if (statusLabel.isNotEmpty && statusLabel != headline) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusLabel,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                        if (message.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(message, style: const TextStyle(fontSize: 15, color: CG.ink, height: 1.4)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (qualityIssues.isNotEmpty) ...[
              const SizedBox(height: 16),
              _QualityCard(issues: qualityIssues),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionTitle(s.whatToDoNow),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (final (i, action) in actions.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: statusColor,
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(action, style: const TextStyle(fontSize: 15, height: 1.4, color: CG.ink)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            if (diagnoses.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionTitle(s.whatWeFound),
              ...diagnoses.map((d) => _FindingCard(finding: d, color: _colorForSeverity(d['severity'] as String? ?? ''))),
            ],
            if (scanId != null) ...[
              const SizedBox(height: 20),
              _ReviewCard(
                scanId: scanId,
                initialVerdict: review?['verdict'] as String?,
                initialNotes: review?['notes'] as String?,
              ),
            ],
            const SizedBox(height: 12),
            Card(
              child: ExpansionTile(
                leading: const Icon(Icons.science_outlined, color: CG.muted),
                title: Text(s.technicalDetails, style: const TextStyle(fontSize: 14)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (diagnosticoGeneral != null && diagnosticoGeneral.isNotEmpty)
                    Text(diagnosticoGeneral, style: const TextStyle(fontSize: 13, height: 1.5, color: CG.muted)),
                  const SizedBox(height: 8),
                  Text('${s.confidence}: $confidencePercent', style: const TextStyle(fontSize: 13, color: CG.muted)),
                  if (modelsAgree) ...[
                    const SizedBox(height: 4),
                    Text(s.modelsAgree, style: const TextStyle(fontSize: 13, color: CG.muted)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: Text(s.back),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CG.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 20, color: CG.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.disclaimer,
                      style: const TextStyle(fontSize: 12, color: CG.muted, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorForStatus(String status) {
    switch (status) {
      case 'critical':
        return Colors.red.shade700;
      case 'suspicious':
        return CG.amber;
      case 'healthy':
        return CG.field;
      default:
        return Colors.grey;
    }
  }

  IconData _iconForStatus(String status) {
    switch (status) {
      case 'critical':
        return Icons.warning_amber_rounded;
      case 'suspicious':
        return Icons.visibility_outlined;
      case 'healthy':
        return Icons.check_circle_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  Color _colorForSeverity(String severity) {
    switch (severity) {
      case 'critical':
        return Colors.red.shade700;
      case 'suspicious':
        return CG.amber;
      default:
        return Colors.grey;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Un hallazgo: nombre, certeza en palabras, lo que vimos y qué hacer
class _FindingCard extends StatelessWidget {
  final Map<String, dynamic> finding;
  final Color color;

  const _FindingCard({required this.finding, required this.color});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final type = finding['type'] as String? ?? '';
    final label = finding['diagnosisLabel'] as String? ?? '';
    final percent = (finding['precisionPercent'] as num?)?.toInt() ?? 0;
    final level = finding['certainty'] as String? ??
        (percent >= 80 ? 'high' : percent >= 60 ? 'medium' : 'low');
    final saw = finding['symptoms'] as String? ?? '';
    final todo = finding['recommendation'] as String? ?? '';

    Widget block(String title, String text) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: CG.muted)),
              const SizedBox(height: 3),
              Text(text, style: const TextStyle(fontSize: 14, height: 1.45, color: CG.ink)),
            ],
          ),
        );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 4)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(type == 'wound' ? Icons.healing_outlined : Icons.medical_services_outlined, color: color, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: CG.ink)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                s.certainty(level, percent),
                style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 12),
              ),
            ),
            if (saw.isNotEmpty) block(s.whatWeSaw, saw),
            if (todo.isNotEmpty) block(s.whatToDo, todo),
          ],
        ),
      ),
    );
  }
}

class _QualityCard extends StatelessWidget {
  final List<String> issues;

  const _QualityCard({required this.issues});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CG.amberSoft.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CG.amber.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_camera_outlined, color: CG.amber, size: 20),
              const SizedBox(width: 8),
              Text(s.qualityTitle, style: const TextStyle(fontWeight: FontWeight.w700, color: CG.ink)),
            ],
          ),
          const SizedBox(height: 8),
          ...issues.map((i) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('→ ${s.qualityIssue(i)}', style: const TextStyle(fontSize: 13, color: CG.ink)),
              )),
          const SizedBox(height: 4),
          Text(s.qualityHint, style: const TextStyle(fontSize: 12, color: CG.muted)),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatefulWidget {
  final String scanId;
  final String? initialVerdict;
  final String? initialNotes;

  const _ReviewCard({required this.scanId, this.initialVerdict, this.initialNotes});

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
  late final TextEditingController _notes = TextEditingController(text: widget.initialNotes ?? '');
  String? _verdict;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _verdict = widget.initialVerdict;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit(String verdict) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final res = await ApiService.reviewScan(widget.scanId, verdict: verdict, notes: _notes.text.trim());
    if (!mounted) return;
    final ok = res['success'] == true;
    setState(() {
      _saving = false;
      if (ok) _verdict = verdict;
    });
    messenger.showSnackBar(SnackBar(content: Text(ok ? s.reviewSaved : s.reviewError)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget option(String verdict, String label, IconData icon) {
      final onPressed = _saving ? null : () => _submit(verdict);
      return _verdict == verdict
          ? FilledButton.icon(onPressed: onPressed, icon: Icon(icon, size: 18), label: Text(label))
          : OutlinedButton.icon(onPressed: onPressed, icon: Icon(icon, size: 18), label: Text(label));
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.reviewTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(s.reviewHint, style: const TextStyle(fontSize: 13, color: CG.muted)),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              maxLength: 500,
              maxLines: 2,
              decoration: InputDecoration(labelText: s.reviewNotes),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                option('confirmed', s.reviewConfirm, Icons.check),
                option('rejected', s.reviewReject, Icons.close),
                option('unsure', s.reviewUnsure, Icons.help_outline),
              ],
            ),
            if (_verdict != null) ...[
              const SizedBox(height: 8),
              Text(s.reviewCurrent(_verdict!), style: const TextStyle(fontSize: 12, color: CG.muted)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImageWithOverlays extends StatelessWidget {
  final String imageUrl;
  final List<dynamic> wounds;
  final double imageWidth;
  final double imageHeight;
  final String Function(String key) labelFor;

  const _ImageWithOverlays({
    required this.imageUrl,
    required this.wounds,
    required this.imageWidth,
    required this.imageHeight,
    required this.labelFor,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cw = constraints.maxWidth;
        final ch = constraints.maxHeight;
        final scale = (cw / imageWidth) < (ch / imageHeight) ? cw / imageWidth : ch / imageHeight;
        final dispW = imageWidth * scale;
        final dispH = imageHeight * scale;
        final offsetX = (cw - dispW) / 2;
        final offsetY = (ch - dispH) / 2;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Center(child: Icon(Icons.broken_image, size: 48)),
              ),
            ),
            if (wounds.isNotEmpty)
              ...wounds.map<Widget>((wound) {
                final map = wound as Map<String, dynamic>;
                final x = (map['x'] as num?)?.toDouble() ?? 0.0;
                final y = (map['y'] as num?)?.toDouble() ?? 0.0;
                final widthPx = (map['width'] as num?)?.toDouble() ?? 0.0;
                final heightPx = (map['height'] as num?)?.toDouble() ?? 0.0;
                final confidence = (map['confidence'] as num?)?.toDouble() ?? 0.0;
                final classKey = map['class'] as String? ?? 'wound';
                final label = labelFor(classKey);
                final color = (classKey == 'larvae_visible' || classKey == 'myiasis_suspect')
                    ? Colors.red
                    : Colors.orange;
                final left = x - widthPx / 2;
                final top = y - heightPx / 2;
                return Positioned(
                  left: offsetX + left * scale,
                  top: offsetY + top * scale,
                  width: widthPx * scale,
                  height: heightPx * scale,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: color, width: 2.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.9),
                          borderRadius: const BorderRadius.only(
                            bottomRight: Radius.circular(4),
                          ),
                        ),
                        child: Text(
                          '$label ${(confidence * 100).toInt()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}
