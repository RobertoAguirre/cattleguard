import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/locale_controller.dart';
import '../theme/cattleguard_theme.dart';

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, this.compact = false, this.onDark = false});

  final bool compact;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>();
    final isEn = locale.isEnglish;
    final fg = onDark ? CG.white : CG.fieldDeep;
    final border = onDark
        ? CG.white.withValues(alpha: 0.28)
        : CG.field.withValues(alpha: 0.35);

    if (compact || onDark) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: locale.toggle,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: border),
            ),
            child: Text(
              isEn ? 'ES' : 'EN',
              style: TextStyle(
                color: onDark ? CG.amberSoft : CG.field,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                fontSize: 12,
              ),
            ),
          ),
        ),
      );
    }

    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'en', label: Text('EN')),
        ButtonSegment(value: 'es', label: Text('ES')),
      ],
      selected: {isEn ? 'en' : 'es'},
      onSelectionChanged: (set) {
        locale.setLocale(Locale(set.first));
      },
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: WidgetStatePropertyAll(fg),
      ),
    );
  }
}
