import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/livestock_repository.dart' show AnimalStatus;

/// `LivestockVisuals` palette.
abstract final class LivestockVisuals {
  static const ink = Color(0xFF24342D);
  static const secondary = Color(0xFF66766F);
  static const pale = Color(0xFFF1F5F9);
  static const border = Color(0xFFE5ECE8);
  static const mint = Color(0xFFE8F9EE);
  static const error = Color(0xFFAE4141);
  static const errorBackground = Color(0xFFFFF0F0);
  static const destructive = Color(0xFFDF6262);
  static const sold = Color(0xFFFFF7DF);
  static const soldText = Color(0xFF806014);

  static const menuShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(14)),
    side: BorderSide(color: border),
  );
}

InputDecoration livestockInputDecoration({
  required double minHeight,
  required double radius,
  required EdgeInsetsGeometry padding,
  String? hint,
  double hintSize = 12,
}) => InputDecoration(
      hintText: hint,
      hintStyle: poppinsStyle(fontSize: hintSize, color: neutralSlate),
      constraints: BoxConstraints(minHeight: minHeight),
      contentPadding: padding,
      filled: true,
      fillColor: LivestockVisuals.pale,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide.none,
      ),
    );

/// `LsText`.
class LsText extends StatelessWidget {
  const LsText(
    this.value, {
    super.key,
    this.size = 13,
    this.bold = false,
    this.color = LivestockVisuals.ink,
    this.modifier,
    this.textAlign,
  });

  final String value;
  final int size;
  final bool bold;
  final Color color;
  final Key? modifier;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
        value,
        key: modifier,
        textAlign: textAlign,
        style: poppinsStyle(
          fontSize: size.toDouble(),
          height: (size + 5).toDouble(),
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          color: color,
        ),
      );
}

/// `LsAction`.
class LsAction extends StatelessWidget {
  const LsAction(
    this.label, {
    super.key,
    required this.onPressed,
    this.primary = false,
    this.enabled = true,
    this.icon,
    this.iconSize = 20,
    this.expand = false,
    this.actionKey,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final bool enabled;
  final String? icon;
  final int iconSize;
  final bool expand;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          SvgIcon(icon!, size: iconSize.toDouble(), color: primary ? Colors.white : primaryGreen),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: poppinsStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: primary ? (enabled ? Colors.white : primaryGreen) : primaryGreen,
            ),
          ),
        ),
      ],
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final button = primary
        ? FilledButton(
            key: actionKey,
            onPressed: enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: primaryGreenAccent,
              foregroundColor: Colors.white,
              disabledBackgroundColor: primaryGreenAccent.withValues(alpha: 0.22),
              disabledForegroundColor: primaryGreen,
              minimumSize: const Size(0, 48),
              shape: shape,
            ),
            child: child,
          )
        : OutlinedButton(
            key: actionKey,
            onPressed: enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryGreen,
              backgroundColor: icon != null ? Colors.white : Colors.transparent,
              side: const BorderSide(color: primaryGreenAccent),
              minimumSize: const Size(0, 48),
              shape: shape,
            ),
            child: child,
          );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class LsNotice extends StatelessWidget {
  const LsNotice(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: error ? LivestockVisuals.errorBackground : LivestockVisuals.pale,
          borderRadius: BorderRadius.circular(12),
        ),
        child: LsText(
          text,
          size: 12,
          color: error ? LivestockVisuals.error : LivestockVisuals.secondary,
        ),
      );
}

class LsLoading extends StatelessWidget {
  const LsLoading(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(color: primaryGreen, strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            LsText(label, size: 12, color: LivestockVisuals.secondary),
          ],
        ),
      );
}

class LsReadIssue extends StatelessWidget {
  const LsReadIssue(this.label, {super.key, required this.stale, required this.onRetry});

  final String label;
  final bool stale;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LsText(label, size: 11, color: LivestockVisuals.secondary),
              if (stale) LsText(l.ls_stale, size: 10, color: LivestockVisuals.secondary),
            ],
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: LsText(l.ls_retry, size: 11, bold: true, color: primaryGreen),
        ),
      ],
    );
  }
}

class LsEmpty extends StatelessWidget {
  const LsEmpty(this.title, this.detail, {super.key});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: LivestockVisuals.mint,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const SvgIcon('ic_cow', size: 36, color: primaryGreen),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: poppinsStyle(fontSize: 15, height: 20, fontWeight: FontWeight.w600),
            ),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: poppinsStyle(fontSize: 12, height: 18, color: LivestockVisuals.secondary),
            ),
          ],
        ),
      );
}

class LsSearch extends StatefulWidget {
  const LsSearch({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<LsSearch> createState() => _LsSearchState();
}

class _LsSearchState extends State<LsSearch> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant LsSearch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && _controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LsSearchInput(
        fieldKey: const ValueKey('livestock_search'),
        controller: _controller,
        hint: AppLocalizations.of(context).ls_search,
        onChanged: widget.onChanged,
      );
}

class LsSearchInput extends StatelessWidget {
  const LsSearchInput({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
      key: fieldKey,
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: poppinsStyle(fontSize: 13, height: 18, color: LivestockVisuals.ink),
      decoration: livestockInputDecoration(
        minHeight: 46,
        radius: 14,
        hint: hint,
        hintSize: 13,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ).copyWith(
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 14, right: 9),
          child: SvgIcon('ic_search', size: 20, color: neutralSlate),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 43, minHeight: 20),
      ),
    );
}

class LsField extends StatefulWidget {
  const LsField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.help,
    required this.tag,
    this.error,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String label;
  final String help;
  final String tag;
  final String? error;
  final bool enabled;

  @override
  State<LsField> createState() => _LsFieldState();
}

class _LsFieldState extends State<LsField> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant LsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LsText(widget.label, bold: true),
        const SizedBox(height: 5),
        TextField(
          key: ValueKey(widget.tag),
          controller: _controller,
          onChanged: widget.onChanged,
          enabled: widget.enabled,
          style: poppinsStyle(fontSize: 13),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: LivestockVisuals.pale,
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: error != null ? LivestockVisuals.error : LivestockVisuals.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: error != null ? LivestockVisuals.error : LivestockVisuals.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: error != null ? LivestockVisuals.error : primaryGreen),
            ),
            helperText: error ?? widget.help,
            helperStyle: poppinsStyle(
              fontSize: 11,
              color: error != null ? LivestockVisuals.error : LivestockVisuals.secondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// `LsModal`: full-screen scrim with a white rounded card.
Future<void> showLsModal({
  required BuildContext context,
  required String title,
  required Widget content,
  required List<Widget> actions,
  VoidCallback? onDismiss,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Dialog(
      insetPadding: const EdgeInsets.all(22),
      backgroundColor: Colors.transparent,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 640),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: poppinsStyle(fontSize: 15, height: 20, fontWeight: FontWeight.w700, color: primaryGreen),
                  ),
                  const SizedBox(height: 16),
                  Flexible(child: SingleChildScrollView(child: content)),
                  const SizedBox(height: 16),
                  Row(children: actions.map((action) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4.5), child: action))).toList()),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

String livestockSpeciesIcon(String name) => switch (name.trim().toLowerCase()) {
      'bovino' => 'ls_species_bovino',
      'ovino' => 'ls_species_ovino',
      'caprino' => 'ls_species_caprino',
      'porcino' => 'ls_species_porcino',
      'equino' => 'ls_species_equino',
      _ => 'ic_folder',
    };

String livestockInitials(String name, String lastName) {
  final parts = [name, lastName]
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .map((part) => part.substring(0, 1).toUpperCase())
      .join();
  return parts.isEmpty ? '?' : parts;
}

String statusBadge(AppLocalizations l, AnimalStatus status) => switch (status) {
      AnimalStatus.ACTIVO => l.ls_badge_active,
      AnimalStatus.INACTIVO => l.ls_badge_inactive,
      AnimalStatus.VENDIDO => l.ls_badge_sold,
      AnimalStatus.FALLECIDO => l.ls_badge_dead,
    };

String statusName(AppLocalizations l, AnimalStatus status) => switch (status) {
      AnimalStatus.ACTIVO => l.ls_active,
      AnimalStatus.INACTIVO => l.ls_inactive,
      AnimalStatus.VENDIDO => l.ls_sold,
      AnimalStatus.FALLECIDO => l.ls_dead,
    };

String animalFailureText(AppLocalizations l, AuthFailure error) {
  if (error.code == 'UNCERTAIN') return l.animal_uncertain;
  if (error.code == 'DUPLICATE_ANIMAL_CODE') return l.animal_duplicate;
  if (error.code == 'INVENTORY_LIMIT_REACHED') return l.animal_limit;
  if (error.status == 400) return l.animal_validation;
  if (error.status == 403 || error.problem == AuthProblem.forbidden) return l.animal_forbidden;
  if (error.status == 404) return l.animal_missing;
  if (error.problem == AuthProblem.network) return l.animal_network;
  return l.animal_error;
}

String animalMutationFailureText(AppLocalizations l, AuthFailure error) {
  if (error.code == 'ANIMAL_VERSION_CONFLICT') return l.animal_conflict;
  if (error.code == 'UNCERTAIN') return l.animal_mutation_uncertain;
  return animalFailureText(l, error);
}

class AnimalSpeciesImage extends StatelessWidget {
  const AnimalSpeciesImage(this.species, {super.key, this.photoUrl, this.edge = 73});

  final String species;
  final String? photoUrl;
  final int edge;

  @override
  Widget build(BuildContext context) {
    final uri = photoUrl == null ? null : Uri.tryParse(photoUrl!);
    final remote = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty && uri.userInfo.isEmpty;
    return Container(
      width: edge.toDouble(),
      height: edge.toDouble(),
      decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(24)),
      alignment: Alignment.center,
      child: remote
          ? Image.network(
              photoUrl!,
              width: (edge - 20).toDouble(),
              height: (edge - 20).toDouble(),
              errorBuilder: (context, error, stack) => SvgIcon(livestockSpeciesIcon(species), size: (edge - 20).toDouble()),
            )
          : SvgIcon(livestockSpeciesIcon(species), size: (edge - 20).toDouble()),
    );
  }
}

/// Shared animal status pill colors.
({Color background, Color foreground}) animalStatusColors(AnimalStatus status) => switch (status) {
      AnimalStatus.ACTIVO => (background: LivestockVisuals.mint, foreground: primaryGreen),
      AnimalStatus.INACTIVO => (background: LivestockVisuals.pale, foreground: LivestockVisuals.secondary),
      AnimalStatus.VENDIDO => (background: LivestockVisuals.sold, foreground: LivestockVisuals.soldText),
      AnimalStatus.FALLECIDO => (background: LivestockVisuals.errorBackground, foreground: LivestockVisuals.error),
    };

