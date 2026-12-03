import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../l10n/app_strings.dart';
import '../services/api_service.dart';
import '../theme/cattleguard_theme.dart';
import '../widgets/language_toggle.dart';
import 'scan_result_screen.dart';
import 'home_screen.dart';

const String _kDemoImageUrl =
    'https://images.unsplash.com/photo-1546445317-29f4545e9d53?w=800';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  bool _demoLoading = false;
  String? _demoError;

  Future<void> _runDemo() async {
    final s = S.of(context);
    setState(() {
      _demoLoading = true;
      _demoError = null;
    });
    try {
      final bytes = (await http.get(Uri.parse(_kDemoImageUrl))).bodyBytes;
      final res = await ApiService.uploadScan(
        rgbBytes: bytes,
        thermalBytes: bytes,
        source: 'demo',
      );
      if (!mounted) return;
      if (res['_status'] == 201 && res['scan'] != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ScanResultScreen(
              scan: res['scan'] as Map<String, dynamic>,
            ),
          ),
        );
      } else {
        setState(() {
          _demoError = res['message'] as String? ?? s.demoError;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _demoError = e.toString());
      }
    } finally {
      if (mounted) setState(() => _demoLoading = false);
    }
  }

  void _goToApp() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Scaffold(
      backgroundColor: CG.canvas,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              CG.fieldDeep,
              CG.field,
              Color(0xFF3D5C3A),
            ],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -80,
              top: -40,
              child: IgnorePointer(
                child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        CG.amberSoft.withValues(alpha: 0.22),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        children: [
                          Text(
                            'CattleGuard',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: CG.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          const LanguageToggle(onDark: true),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 48 : 22,
                      vertical: 28,
                    ),
                    sliver: softList(theme, s, isWide),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget softList(ThemeData theme, S s, bool isWide) {
    return SliverList(
      delegate: SliverChildListDelegate([
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: CG.white.withValues(alpha: 0.28)),
                  ),
                  child: Text(
                    'AgTech · Animal Health · 2026',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: CG.amberSoft,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'SEE THE WOUND BEFORE THE OUTBREAK',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: CG.amberSoft,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.landingHeadline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: CG.white,
                    height: 1.12,
                    fontSize: isWide ? 44 : 32,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.landingSub,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: CG.white.withValues(alpha: 0.78),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  s.tryInSeconds,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: CG.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          onPressed: _demoLoading ? null : _runDemo,
                          icon: _demoLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: CG.white,
                                  ),
                                )
                              : const Icon(Icons.play_arrow_rounded, size: 26),
                          label: Text(
                            _demoLoading ? s.loadingDemo : s.tryDemo,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: CG.amber,
                            foregroundColor: CG.fieldDeep,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _goToApp,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: CG.white,
                            side: BorderSide(
                              color: CG.white.withValues(alpha: 0.45),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(s.enterApp),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_demoError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _demoError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFFFB4A8), fontSize: 13),
                  ),
                ],
                const SizedBox(height: 36),
                _DetectSection(s: s, theme: theme),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _DetectSection extends StatelessWidget {
  const _DetectSection({required this.s, required this.theme});

  final S s;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CG.paper,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.whatWeDetect,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            s.whatWeDetectSub,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CG.fieldDeep.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CG.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.priorityFocus.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: CG.amber,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.screwwormTitle,
                  style: theme.textTheme.titleMedium?.copyWith(color: CG.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  s.screwwormDesc,
                  style: theme.textTheme.bodyMedium?.copyWith(color: CG.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _ListCard(
            title: s.diseasesTitle,
            items: s.diseaseItems,
            icon: Icons.medical_services_outlined,
          ),
          const SizedBox(height: 12),
          _ListCard(
            title: s.woundsTitle,
            items: s.woundItems,
            icon: Icons.healing_outlined,
          ),
          const SizedBox(height: 12),
          Text(
            s.comingSoonThermal,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: CG.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.title,
    required this.items,
    required this.icon,
  });

  final String title;
  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CG.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CG.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: CG.field),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: CG.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('→  ', style: TextStyle(color: CG.amber, fontWeight: FontWeight.w700)),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodyMedium?.copyWith(color: CG.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
