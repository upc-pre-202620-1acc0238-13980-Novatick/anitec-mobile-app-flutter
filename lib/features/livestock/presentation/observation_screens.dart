import 'package:flutter/material.dart';

import '../../../core/date_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/livestock_repository.dart';
import 'animal_screens.dart';
import 'livestock_view_model.dart';
import 'livestock_visuals.dart';

String formatObservationDate(String value, String locale) => CivilDates.label(value, locale);

class ObservationCard extends StatelessWidget {
  const ObservationCard(this.item, {super.key});

  final AnimalObservation item;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final metadata = [
      if (item.authorName != null) item.authorName!,
      if (item.date != null) formatObservationDate(item.date!, locale),
    ].join(' · ');
    return Container(
      key: ValueKey('observation_${item.id}'),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const PositionedDirectional(
            top: 0,
            bottom: 0,
            start: 0,
            width: 3,
            child: ColoredBox(color: primaryGreenAccent),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(19, 10, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LsText(item.text, size: 11),
                if (metadata.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  LsText(metadata, size: 9, color: LivestockVisuals.secondary),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ObservationContent extends StatelessWidget {
  const _ObservationContent({required this.value, required this.onRetry, this.recent = false});

  final ReadState<List<AnimalObservation>> value;
  final VoidCallback onRetry;
  final bool recent;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = value.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (value.loading) LsLoading(l.ls_loading),
        if (value.failed) ...[
          LsNotice(l.obs_read_error, error: true),
          LsAction(l.ls_retry, onPressed: onRetry),
        ],
        if (items != null) ...[
          if (items.isEmpty) LsNotice(l.obs_empty),
          for (final item in recent ? items.take(1) : items) ...[
            ObservationCard(item),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed, this.enabled = true});

  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: enabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: primaryGreen),
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const SvgIcon('ls_plus_official', size: 20, color: primaryGreen),
      label: LsText(l.obs_add, size: 12, bold: true, color: primaryGreen),
    );
  }
}

class ObservationSection extends StatelessWidget {
  const ObservationSection({
    super.key,
    required this.id,
    required this.state,
    required this.vm,
    required this.onAll,
    required this.onAdd,
  });

  final String id;
  final ObservationState state;
  final AnimalObservationViewModel vm;
  final VoidCallback onAll;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final current = state.animalId == id
        ? state.items
        : const ReadState<List<AnimalObservation>>(loading: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: LsText(l.obs_title, bold: true)),
            TextButton(
              onPressed: state.busy ? null : onAll,
              child: LsText(
                current.value == null ? l.obs_all_unknown : l.obs_all(current.value!.length),
                size: 10,
                color: primaryGreen,
              ),
            ),
          ],
        ),
        LsText(l.obs_hint, size: 10, color: LivestockVisuals.secondary),
        _ObservationContent(value: current, onRetry: () => vm.load(id), recent: true),
        _AddButton(onPressed: onAdd, enabled: !state.busy),
      ],
    );
  }
}

class ReadOnlyObservationSection extends StatelessWidget {
  const ReadOnlyObservationSection({
    super.key,
    required this.value,
    required this.onRetry,
    required this.onAll,
  });

  final ReadState<List<AnimalObservation>> value;
  final VoidCallback onRetry;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: LsText(l.obs_title, bold: true)),
            TextButton(
              key: const ValueKey('vet_observations_all'),
              onPressed: onAll,
              child: LsText(
                value.value == null ? l.obs_all_unknown : l.obs_all(value.value!.length),
                size: 10,
                color: primaryGreen,
              ),
            ),
          ],
        ),
        _ObservationContent(value: value, onRetry: onRetry, recent: true),
      ],
    );
  }
}

class ReadOnlyObservationList extends StatelessWidget {
  const ReadOnlyObservationList({
    super.key,
    required this.value,
    required this.onRetry,
    required this.onBack,
  });

  final ReadState<List<AnimalObservation>> value;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimalPage(
      title: l.obs_title,
      pinnedHeader: true,
      onBack: onBack,
      centered: true,
      children: [_ObservationContent(value: value, onRetry: onRetry)],
    );
  }
}

class ObservationListScreen extends StatelessWidget {
  const ObservationListScreen({
    super.key,
    required this.id,
    required this.state,
    required this.vm,
    required this.onBack,
    required this.onAdd,
  });

  final String id;
  final ObservationState state;
  final AnimalObservationViewModel vm;
  final VoidCallback onBack;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimalPage(
      title: l.obs_title,
      pinnedHeader: true,
      onBack: onBack,
      centered: true,
      children: [
        _ObservationContent(
          value: state.animalId == id ? state.items : const ReadState(loading: true),
          onRetry: () => vm.load(id),
        ),
        _AddButton(onPressed: onAdd, enabled: !state.busy),
      ],
    );
  }
}

class ObservationForm extends StatefulWidget {
  const ObservationForm({
    super.key,
    required this.animal,
    required this.state,
    required this.vm,
    required this.onBack,
    required this.onConfirmed,
  });

  final AnimalDetail? animal;
  final ObservationState state;
  final AnimalObservationViewModel vm;
  final VoidCallback onBack;
  final VoidCallback onConfirmed;

  @override
  State<ObservationForm> createState() => _ObservationFormState();
}

class _ObservationFormState extends State<ObservationForm> {
  String _text = '';
  bool _attempted = false;
  String? _confirmed;

  @override
  void didUpdateWidget(covariant ObservationForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final animal = widget.animal;
    if (animal != null && widget.state.confirmedFor == animal.id && _confirmed != animal.id) {
      _confirmed = animal.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.vm.begin();
        widget.onConfirmed();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final animal = widget.animal;
    if (animal == null) {
      return AnimalPage(
        title: l.obs_add,
        pinnedHeader: true,
        onBack: widget.onBack,
        centered: true,
        children: [LsNotice(l.animal_missing, error: true)],
      );
    }
    final error = widget.state.errors[animal.id];
    return AnimalPage(
      title: l.obs_add,
      pinnedHeader: true,
      onBack: widget.onBack,
      busy: widget.state.busy,
      centered: true,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: LivestockVisuals.border),
          ),
          child: Row(
            children: [
              AnimalSpeciesImage(animal.species, photoUrl: animal.photoUrl),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LsText(
                      animal.name?.trim().isNotEmpty == true ? animal.name! : animal.code,
                      size: 18,
                      bold: true,
                      color: primaryGreen,
                    ),
                    LsText('${animal.code} · ${animal.species}', size: 12, color: LivestockVisuals.secondary),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: vetShortcutBackground,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              const SvgIcon('ls_document_official', size: 20, color: primaryGreen),
              const SizedBox(width: 9),
              Expanded(child: LsText(l.obs_info, size: 10, color: LivestockVisuals.secondary)),
            ],
          ),
        ),
        const SizedBox(height: 13),
        LsText(l.obs_label, size: 12),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('observation_text'),
          onChanged: (value) => setState(() => _text = value),
          enabled: !widget.state.busy,
          maxLines: null,
          minLines: 4,
          style: poppinsStyle(fontSize: 12),
          decoration: InputDecoration(
            hintText: l.obs_placeholder,
            hintStyle: poppinsStyle(fontSize: 12, color: LivestockVisuals.secondary),
            filled: true,
            fillColor: LivestockVisuals.pale,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: primaryGreen),
            ),
          ),
        ),
        if (_attempted && !validObservationText(_text))
          LsText(l.obs_invalid, size: 11, color: LivestockVisuals.error),
        if (error != null)
          LsNotice(
            switch (error) {
              AuthFailure(code: 'UNCERTAIN') => l.obs_uncertain,
              AuthFailure(status: 403) => l.animal_forbidden,
              AuthFailure(status: 404) => l.animal_missing,
              AuthFailure(status: 400) => l.obs_invalid,
              _ => l.obs_save_error,
            },
            error: true,
          ),
        if (error?.code == 'UNCERTAIN') ...[
          LsAction(l.obs_check, onPressed: () => widget.vm.load(animal.id)),
          if (widget.state.items.value != null)
            for (final item in widget.state.items.value!) ObservationCard(item),
          if (widget.state.items.loading) LsLoading(l.ls_loading),
          if (widget.state.items.failed) LsNotice(l.obs_read_error, error: true),
          LsAction(
            l.obs_allow,
            enabled: widget.state.animalId == animal.id &&
                widget.state.items.value != null &&
                !widget.state.items.failed &&
                !widget.state.items.loading,
            onPressed: () => widget.vm.acknowledge(animal.id),
          ),
        ],
        if (widget.state.busy) LsLoading(l.obs_saving),
        LsAction(
          l.obs_save,
          actionKey: const ValueKey('observation_save'),
          expand: true,
          primary: true,
          enabled: !widget.state.busy && error?.code != 'UNCERTAIN',
          onPressed: () {
            setState(() => _attempted = true);
            if (validObservationText(_text)) widget.vm.save(animal.id, _text);
          },
        ),
        TextButton(
          onPressed: widget.state.busy ? null : widget.onBack,
          child: LsText(l.ls_cancel, size: 11, color: LivestockVisuals.secondary),
        ),
      ],
    );
  }
}
