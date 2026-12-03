import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/app_strings.dart';
import '../services/api_service.dart';
import '../theme/cattleguard_theme.dart';
import '../widgets/language_toggle.dart';

const _labels = [
  'fresh_wound',
  'myiasis_suspect',
  'larvae_visible',
  'healed_scar',
  'healthy_skin',
  'lumpy_skin',
  'other',
];

const _regions = [
  'navel',
  'ear',
  'head',
  'neck_back',
  'flank',
  'legs_hooves',
  'tail_genital',
  'udder',
  'full_body',
  'other',
];

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.adminTitle),
          actions: const [LanguageToggle(compact: true)],
          bottom: TabBar(
            labelColor: CG.amberSoft,
            unselectedLabelColor: CG.white,
            indicatorColor: CG.amber,
            tabs: [
              Tab(icon: const Icon(Icons.add_photo_alternate_outlined), text: s.adminTabSamples),
              Tab(icon: const Icon(Icons.fact_check_outlined), text: s.adminTabReviewed),
              Tab(icon: const Icon(Icons.model_training), text: s.adminTabModel),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_SamplesTab(), _ReviewedTab(), _ModelTab()],
        ),
      ),
    );
  }
}

/// Selector de etiqueta + zona del cuerpo reutilizable
class _LabelRegionFields extends StatelessWidget {
  final String label;
  final String region;
  final ValueChanged<String> onLabel;
  final ValueChanged<String> onRegion;

  const _LabelRegionFields({
    required this.label,
    required this.region,
    required this.onLabel,
    required this.onRegion,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: label,
          decoration: InputDecoration(labelText: s.adminLabel),
          items: _labels
              .map((k) => DropdownMenuItem(value: k, child: Text(s.sampleLabel(k))))
              .toList(),
          onChanged: (v) => v != null ? onLabel(v) : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: region,
          decoration: InputDecoration(labelText: s.adminRegion),
          items: _regions
              .map((k) => DropdownMenuItem(value: k, child: Text(s.regionLabel(k))))
              .toList(),
          onChanged: (v) => v != null ? onRegion(v) : null,
        ),
      ],
    );
  }
}

// ---------------- Muestras ----------------

class _SamplesTab extends StatefulWidget {
  const _SamplesTab();

  @override
  State<_SamplesTab> createState() => _SamplesTabState();
}

class _SamplesTabState extends State<_SamplesTab> {
  final _picker = ImagePicker();
  final _notes = TextEditingController();
  String _label = 'fresh_wound';
  String _region = 'other';
  int _everySeconds = 2;
  List<XFile> _images = [];
  XFile? _video;
  bool _uploading = false;
  List<dynamic> _samples = [];
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final res = await ApiService.adminSamples();
    final overview = await ApiService.adminOverview();
    if (!mounted) return;
    setState(() {
      _samples = res['samples'] as List<dynamic>? ?? [];
      _total = (overview['samples']?['total'] as num?)?.toInt() ?? _samples.length;
    });
  }

  Future<void> _pickImages() async {
    final files = await _picker.pickMultiImage(imageQuality: 90);
    if (files.isNotEmpty) setState(() => _images = files.take(20).toList());
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file != null) setState(() => _video = file);
  }

  Future<void> _upload() async {
    final s = S.of(context);
    if (_images.isEmpty && _video == null) {
      _snack(context, s.adminNothingPicked);
      return;
    }
    setState(() => _uploading = true);
    final images = [
      for (final f in _images) (bytes: await f.readAsBytes(), name: f.name),
    ];
    final video = _video == null
        ? null
        : (bytes: await _video!.readAsBytes(), name: _video!.name.isEmpty ? 'video.mp4' : _video!.name);
    final res = await ApiService.adminUploadSamples(
      images: images,
      video: video,
      label: _label,
      bodyRegion: _region,
      notes: _notes.text.trim(),
      everySeconds: _everySeconds,
    );
    if (!mounted) return;
    setState(() => _uploading = false);
    if (res['success'] == true) {
      final count = (res['count'] as num?)?.toInt() ?? 0;
      final skipped = (res['skipped'] as List<dynamic>? ?? []).length;
      _snack(context, s.adminUploaded(count, skipped));
      setState(() {
        _images = [];
        _video = null;
        _notes.clear();
      });
      _load();
    } else {
      _snack(context, res['message'] as String? ?? s.adminError);
    }
  }

  Future<void> _delete(String id) async {
    final res = await ApiService.adminDeleteSample(id);
    if (!mounted) return;
    if (res['success'] == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.adminUploadTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(s.adminUploadHint, style: const TextStyle(fontSize: 13, color: CG.muted)),
                  const SizedBox(height: 16),
                  _LabelRegionFields(
                    label: _label,
                    region: _region,
                    onLabel: (v) => setState(() => _label = v),
                    onRegion: (v) => setState(() => _region = v),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notes,
                    maxLength: 500,
                    decoration: InputDecoration(labelText: s.reviewNotes),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _uploading ? null : _pickImages,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(s.adminPickImages),
                      ),
                      OutlinedButton.icon(
                        onPressed: _uploading ? null : _pickVideo,
                        icon: const Icon(Icons.videocam_outlined),
                        label: Text(s.adminPickVideo),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_images.isNotEmpty)
                    Text(s.adminImagesPicked(_images.length), style: const TextStyle(color: CG.muted)),
                  if (_video != null) ...[
                    Text('🎬 ${_video!.name}', style: const TextStyle(color: CG.muted)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: _everySeconds,
                      decoration: InputDecoration(labelText: s.adminPickVideo),
                      items: [1, 2, 5]
                          .map((v) => DropdownMenuItem(value: v, child: Text(s.adminFrameEvery(v))))
                          .toList(),
                      onChanged: (v) => setState(() => _everySeconds = v ?? 2),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _uploading ? null : _upload,
                    icon: _uploading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: CG.white),
                          )
                        : const Icon(Icons.cloud_upload_outlined),
                    label: Text(s.adminUpload),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(s.adminSamplesTotal(_total), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(s.adminRecent, style: const TextStyle(color: CG.muted)),
          const SizedBox(height: 12),
          GridView.extent(
            maxCrossAxisExtent: 180,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.8,
            children: _samples.map((e) {
              final m = e as Map<String, dynamic>;
              return Card(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Image.network(
                        m['imageUrl'] as String? ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 0, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.sampleLabel(m['label'] as String? ?? ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  s.regionLabel(m['bodyRegion'] as String? ?? ''),
                                  maxLines: 1,
                                  style: const TextStyle(fontSize: 11, color: CG.muted),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: s.adminDeleteSample,
                            icon: const Icon(Icons.delete_outline, size: 18),
                            onPressed: () => _delete(m['_id'] as String),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ---------------- Escaneos revisados ----------------

class _ReviewedTab extends StatefulWidget {
  const _ReviewedTab();

  @override
  State<_ReviewedTab> createState() => _ReviewedTabState();
}

class _ReviewedTabState extends State<_ReviewedTab> {
  List<dynamic> _scans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiService.adminReviewedScans();
    if (!mounted) return;
    setState(() {
      _scans = res['scans'] as List<dynamic>? ?? [];
      _loading = false;
    });
  }

  Future<void> _send(String scanId) async {
    final s = S.of(context);
    var label = 'fresh_wound';
    var region = 'other';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(s.adminSendToTraining),
          content: _LabelRegionFields(
            label: label,
            region: region,
            onLabel: (v) => setLocal(() => label = v),
            onRegion: (v) => setLocal(() => region = v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.adminSend)),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final res = await ApiService.adminScanToTraining(scanId, label: label, bodyRegion: region);
    if (!mounted) return;
    _snack(context, res['success'] == true ? s.adminSaved : (res['message'] as String? ?? s.adminError));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_scans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(s.adminNoReviewed, textAlign: TextAlign.center, style: const TextStyle(color: CG.muted)),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _scans.length,
        itemBuilder: (context, i) {
          final m = _scans[i] as Map<String, dynamic>;
          final summary = m['aiResults']?['combined']?['summary'] as Map<String, dynamic>?;
          final review = m['review'] as Map<String, dynamic>? ?? {};
          final verdict = review['verdict'] as String? ?? 'unsure';
          final notes = review['notes'] as String? ?? '';
          final sent = m['sentToTraining'] == true;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      m['images']?['rgb'] as String? ?? '',
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(width: 72, height: 72, child: Icon(Icons.broken_image)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary?['headline'] as String? ?? summary?['statusLabel'] as String? ?? '—',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${s.reviewTitle}: ${s.verdictLabel(verdict)}${notes.isNotEmpty ? ' · $notes' : ''}',
                          style: const TextStyle(fontSize: 12, color: CG.muted),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  sent
                      ? Chip(label: Text(s.adminInTraining))
                      : FilledButton(
                          onPressed: () => _send(m['_id'] as String),
                          child: Text(s.adminSend),
                        ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------- Modelo ----------------

class _ModelTab extends StatefulWidget {
  const _ModelTab();

  @override
  State<_ModelTab> createState() => _ModelTabState();
}

class _ModelTabState extends State<_ModelTab> {
  final _model = TextEditingController();
  Map<String, dynamic>? _overview;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final res = await ApiService.adminOverview();
    if (!mounted) return;
    setState(() {
      _overview = res;
      _model.text = res['lesionModel'] as String? ?? '';
    });
  }

  Future<void> _setModel(String model) async {
    final s = S.of(context);
    setState(() => _saving = true);
    final res = await ApiService.adminSetLesionModel(model);
    if (!mounted) return;
    setState(() => _saving = false);
    _snack(context, res['success'] == true ? s.adminSaved : (res['message'] as String? ?? s.adminError));
    _load();
  }

  Future<void> _export() async {
    final s = S.of(context);
    final csv = await ApiService.adminExportCsv();
    if (!mounted) return;
    if (csv == null) {
      _snack(context, s.adminError);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.adminExport),
        content: SizedBox(
          width: 600,
          height: 360,
          child: SingleChildScrollView(
            child: SelectableText(csv, style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.back)),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (ctx.mounted) _snack(ctx, s.adminCopied);
            },
            icon: const Icon(Icons.copy, size: 18),
            label: Text(s.adminCopy),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final o = _overview;
    if (o == null) return const Center(child: CircularProgressIndicator());
    final active = o['lesionModel'] as String?;
    final byLabel = (o['samples']?['byLabel'] as Map<String, dynamic>?) ?? {};
    final reviews = (o['reviews'] as Map<String, dynamic>?) ?? {};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.adminActiveModel, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  active ?? s.adminDefaultModel,
                  style: TextStyle(
                    fontWeight: active != null ? FontWeight.w700 : FontWeight.normal,
                    color: active != null ? CG.field : CG.muted,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _model,
                  decoration: InputDecoration(
                    labelText: s.adminModelField,
                    hintText: 'cattleguard-nws/1',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: _saving ? null : () => _setModel(_model.text.trim()),
                      child: Text(s.adminActivate),
                    ),
                    if (active != null)
                      OutlinedButton(
                        onPressed: _saving ? null : () => _setModel(''),
                        child: Text(s.adminUseDefault),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.adminSamplesTotal((o['samples']?['total'] as num?)?.toInt() ?? 0),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in byLabel.entries) Chip(label: Text('${s.sampleLabel(e.key)}: ${e.value}')),
                    for (final v in ['confirmed', 'rejected', 'unsure'])
                      if (reviews[v] != null) Chip(label: Text('${s.reviewTitle} · ${s.verdictLabel(v)}: ${reviews[v]}')),
                  ],
                ),
                const SizedBox(height: 8),
                Text(s.adminSyncStatus(o['trainingProject'] as String?),
                    style: const TextStyle(fontSize: 12, color: CG.muted)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _export,
                  icon: const Icon(Icons.download_outlined),
                  label: Text(s.adminExport),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.adminRetrainTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final (i, step) in s.adminRetrainSteps.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${i + 1}. $step', style: const TextStyle(height: 1.4)),
                  ),
              ],
            ),
          ),
        ),
        if (o['isOwner'] == true) ...[
          const SizedBox(height: 16),
          const _AdminsCard(),
        ],
      ],
    );
  }
}

/// Gestión de administradores (solo visible para el dueño)
class _AdminsCard extends StatefulWidget {
  const _AdminsCard();

  @override
  State<_AdminsCard> createState() => _AdminsCardState();
}

class _AdminsCardState extends State<_AdminsCard> {
  final _email = TextEditingController();
  List<dynamic> _admins = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final res = await ApiService.adminList();
    if (!mounted) return;
    setState(() => _admins = res['admins'] as List<dynamic>? ?? []);
  }

  Future<void> _run(Future<Map<String, dynamic>> Function() action) async {
    final s = S.of(context);
    setState(() => _saving = true);
    final res = await action();
    if (!mounted) return;
    setState(() => _saving = false);
    _snack(context, res['success'] == true ? s.adminSaved : (res['message'] as String? ?? s.adminError));
    if (res['success'] == true) _email.clear();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.adminAdminsTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(s.adminAdminsHint, style: const TextStyle(fontSize: 13, color: CG.muted)),
            const SizedBox(height: 8),
            for (final a in _admins.cast<Map<String, dynamic>>())
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(a['isOwner'] == true ? Icons.verified_user : Icons.person_outline, color: CG.field),
                title: Text(a['name'] as String? ?? ''),
                subtitle: Text(a['email'] as String? ?? ''),
                trailing: a['isOwner'] == true
                    ? Chip(label: Text(s.adminOwner))
                    : IconButton(
                        tooltip: s.adminRemove,
                        icon: const Icon(Icons.person_remove_outlined),
                        onPressed: _saving ? null : () => _run(() => ApiService.adminRemove(a['_id'] as String)),
                      ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _saving ? null : () => _run(() => ApiService.adminAdd(_email.text.trim())),
              icon: const Icon(Icons.person_add_alt),
              label: Text(s.adminAddAdmin),
            ),
          ],
        ),
      ),
    );
  }
}
