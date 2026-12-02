import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../domain/livestock_repository.dart';
import 'livestock_view_model.dart';
import 'livestock_visuals.dart';

/// `AnimalPage`.
class AnimalPage extends StatelessWidget {
  const AnimalPage({
    super.key,
    required this.title,
    required this.onBack,
    this.busy = false,
    this.subtitle,
    this.centered = false,
    this.actions,
    this.pinnedHeader = false,
    this.titleSize = 21,
    this.children,
    this.child,
  });

  final String title;
  final VoidCallback onBack;
  final bool busy;
  final String? subtitle;
  final bool centered;
  final Widget? actions;
  final bool pinnedHeader;
  final double titleSize;
  final List<Widget>? children;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final heading = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 62),
      child: Row(
        key: const ValueKey('animal_header'),
        children: [
          IconButton(
            onPressed: busy ? null : onBack,
            icon: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(11)),
              alignment: Alignment.center,
              child: const SvgIcon('ic_arrow_left', size: 20),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  key: const ValueKey('animal_header_title'),
                  textAlign: centered ? TextAlign.center : TextAlign.start,
                  style: poppinsStyle(fontSize: titleSize, height: titleSize + 5.25, fontWeight: FontWeight.w700, color: primaryGreen),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    textAlign: centered ? TextAlign.center : TextAlign.start,
                    style: poppinsStyle(fontSize: 12, height: 18, color: LivestockVisuals.secondary),
                  ),
              ],
            ),
          ),
          if (actions != null) actions! else if (centered) const SizedBox(width: 48),
        ],
      ),
    );
    const padding = EdgeInsets.symmetric(horizontal: 28, vertical: 8);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 13,
      children: [
        if (!pinnedHeader) heading,
        ...?children,
        ?child,
      ],
    );
    return PopScope(
      canPop: !busy,
      child: ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pinnedHeader) ...[
              const CattleHeaderBand(),
              Padding(padding: padding, child: heading),
            ],
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!pinnedHeader) const CattleHeaderBand(),
                    Padding(padding: padding, child: content),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class AnimalSelect extends StatelessWidget {
  const AnimalSelect({
    super.key,
    required this.label,
    required this.value,
    required this.choices,
    required this.enabled,
    required this.tag,
    required this.onSelect,
    this.valueColor = LivestockVisuals.ink,
  });

  final String label;
  final String value;
  final List<(String, String)> choices;
  final bool enabled;
  final String tag;
  final ValueChanged<String> onSelect;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LsText(label, size: 12),
        const SizedBox(height: 6),
        PopupMenuButton<String>(
          enabled: enabled && choices.isNotEmpty,
          tooltip: label,
          position: PopupMenuPosition.under,
          shape: LivestockVisuals.menuShape,
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 6,
          padding: EdgeInsets.zero,
          onSelected: onSelect,
          itemBuilder: (context) => [
            for (final choice in choices)
              PopupMenuItem(
                value: choice.$1,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                child: LsText(choice.$2, size: 12),
              ),
          ],
          child: Container(
            key: ValueKey(tag),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(color: LivestockVisuals.pale, borderRadius: BorderRadius.circular(13)),
            child: Row(
              children: [
                Expanded(child: LsText(value, size: 12, color: valueColor)),
                const SvgIcon('animal_dropdown_official', width: 10, height: 6),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AnimalField extends StatefulWidget {
  const AnimalField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.help,
    required this.tag,
    this.errorText,
    this.enabled = true,
    this.placeholder = '',
    this.trailing,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String label;
  final String help;
  final String tag;
  final String? errorText;
  final bool enabled;
  final String placeholder;
  final Widget? trailing;

  @override
  State<AnimalField> createState() => _AnimalFieldState();
}

class _AnimalFieldState extends State<AnimalField> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant AnimalField oldWidget) {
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
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LsText(widget.label, size: 12),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
            color: LivestockVisuals.pale,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: error != null
                  ? LivestockVisuals.error
                  : _focus.hasFocus
                      ? primaryGreen
                      : Colors.transparent,
            ),
          ),
          padding: EdgeInsets.only(left: 13, right: widget.trailing == null ? 13 : 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: ValueKey(widget.tag),
                  controller: _controller,
                  focusNode: _focus,
                  onChanged: widget.onChanged,
                  enabled: widget.enabled,
                  style: poppinsStyle(fontSize: 12, height: 19),
                  decoration: InputDecoration(
                    hintText: widget.placeholder.isEmpty ? null : widget.placeholder,
                    hintStyle: poppinsStyle(fontSize: 12, color: LivestockVisuals.secondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (widget.trailing != null) widget.trailing!,
            ],
          ),
        ),
        if (error != null || widget.help.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: LsText(
              error ?? widget.help,
              size: 11,
              color: error != null ? LivestockVisuals.error : LivestockVisuals.secondary,
            ),
          ),
      ],
    );
  }
}

class AnimalBirthField extends StatelessWidget {
  const AnimalBirthField({
    super.key,
    required this.value,
    required this.onChanged,
    this.error,
    required this.enabled,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? error;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimalField(
      value: value,
      onChanged: onChanged,
      label: l.animal_birth,
      help: l.animal_date,
      tag: 'animal_birth',
      errorText: error,
      enabled: enabled,
      trailing: IconButton(
        key: const ValueKey('animal_birth_picker'),
        tooltip: l.animal_choose_date,
        onPressed: enabled
            ? () async {
                final parsed = DateTime.tryParse(value);
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: parsed != null && !parsed.isAfter(now) ? parsed : now,
                  firstDate: DateTime(1900),
                  lastDate: now,
                  helpText: l.animal_birth,
                );
                if (picked != null) {
                  onChanged(
                    '${picked.year.toString().padLeft(4, '0')}-'
                    '${picked.month.toString().padLeft(2, '0')}-'
                    '${picked.day.toString().padLeft(2, '0')}',
                  );
                }
              }
            : null,
        icon: const SvgIcon('ic_calendar', size: 20, color: primaryGreen),
      ),
    );
  }
}

class AnimalRegistrationScreen extends StatefulWidget {
  const AnimalRegistrationScreen({
    super.key,
    required this.state,
    required this.vm,
    required this.onBack,
    required this.onCreated,
  });

  final LivestockState state;
  final LivestockViewModel vm;
  final VoidCallback onBack;
  final ValueChanged<String> onCreated;

  @override
  State<AnimalRegistrationScreen> createState() => _AnimalRegistrationScreenState();
}

class _AnimalRegistrationScreenState extends State<AnimalRegistrationScreen> {
  late String _farm = widget.state.filter.farmId ?? '';
  String _species = '';
  AnimalSex _sex = AnimalSex.DESCONOCIDO;
  String _code = '';
  String _name = '';
  String _breed = '';
  String _birth = '';
  bool _attempted = false;
  String? _createdHandled;

  NewAnimal get _input => NewAnimal(
        farmId: _farm,
        speciesId: _species,
        sex: _sex,
        code: _code.trim().isEmpty ? null : _code,
        name: _name.trim().isEmpty ? null : _name,
        breed: _breed.trim().isEmpty ? null : _breed,
        birthDate: _birth.trim().isEmpty ? null : _birth,
      );

  @override
  void didUpdateWidget(covariant AnimalRegistrationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final created = widget.state.createdAnimal;
    if (created != null && created.id != _createdHandled) {
      _createdHandled = created.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onCreated(created.id);
      });
    }
  }

  void _changeInput(VoidCallback update) {
    setState(update);
    widget.vm.clearCorrectedAnimalInputError(_input);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = widget.state;
    final errors = _attempted ? animalInputErrors(_input) : const <String>{};
    final speciesName = state.species.value?.where((s) => s.id == _species).firstOrNull?.name ?? '';
    final sexes = [
      (AnimalSex.MACHO.name, l.animal_male),
      (AnimalSex.HEMBRA.name, l.animal_female),
      (AnimalSex.DESCONOCIDO.name, l.animal_unspecified),
    ];
    return AnimalPage(
      title: l.animal_title,
      subtitle: l.animal_form_hint,
      busy: state.registering,
      onBack: widget.onBack,
      children: [
        Container(
          key: const ValueKey('animal_preview'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: LivestockVisuals.border),
          ),
          child: Row(
            children: [
              AnimalSpeciesImage(speciesName),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LsText(l.animal_preview, size: 12, color: LivestockVisuals.secondary),
                    LsText(
                      speciesName.isEmpty ? l.animal_choose_species : speciesName,
                      size: 13,
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (state.farms.loading || state.species.loading || state.capacity.loading)
          LsLoading(l.ls_loading),
        if (state.farms.failed || state.species.failed || state.capacity.failed) ...[
          LsNotice(l.ls_partial_error, error: true),
          LsAction(l.ls_retry, onPressed: widget.vm.refreshFoundation),
        ],
        AnimalSelect(
          label: l.animal_farm,
          value: state.farms.value?.where((f) => f.id == _farm).firstOrNull?.name ?? l.animal_select,
          choices: [for (final farm in state.farms.value ?? const []) (farm.id, farm.name)],
          enabled: !state.registering,
          tag: 'animal_farm',
          onSelect: (value) => _changeInput(() => _farm = value),
        ),
        if (state.farms.value?.isEmpty == true) LsText(l.ls_no_farms, size: 11),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: state.registering ? null : () => _addFarm(context),
            child: LsText(l.ls_add_farm, size: 12, color: primaryGreen),
          ),
        ),
        if (errors.contains('farmId'))
          LsText(l.animal_invalid, size: 11, color: LivestockVisuals.error),
        AnimalField(
          value: _code,
          onChanged: (v) => _changeInput(() => _code = v),
          label: l.animal_code,
          help: l.animal_auto,
          tag: 'animal_code',
          errorText: errors.contains('code') ? l.animal_invalid : null,
          enabled: !state.registering,
        ),
        Row(
          children: [
            Expanded(
              child: AnimalSelect(
                label: l.animal_species,
                value: state.species.value?.where((s) => s.id == _species).firstOrNull?.name ?? l.animal_select,
                choices: [for (final species in state.species.value ?? const []) (species.id, species.name)],
                enabled: !state.registering,
                tag: 'animal_species',
                onSelect: (value) => _changeInput(() => _species = value),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnimalSelect(
                label: l.animal_sex,
                value: sexes.firstWhere((entry) => entry.$1 == _sex.name).$2,
                choices: sexes,
                enabled: !state.registering,
                tag: 'animal_sex',
                onSelect: (value) => _changeInput(() => _sex = AnimalSex.values.firstWhere((entry) => entry.name == value)),
              ),
            ),
          ],
        ),
        if (errors.contains('speciesId'))
          LsText(l.animal_invalid, size: 11, color: LivestockVisuals.error),
        AnimalField(
          value: _name,
          onChanged: (v) => _changeInput(() => _name = v),
          label: l.animal_name,
          help: '',
          tag: 'animal_name',
          errorText: errors.contains('name') ? l.animal_invalid : null,
          enabled: !state.registering,
        ),
        AnimalField(
          value: _breed,
          onChanged: (v) => _changeInput(() => _breed = v),
          label: l.animal_breed,
          help: '',
          tag: 'animal_breed',
          errorText: errors.contains('breed') ? l.animal_invalid : null,
          enabled: !state.registering,
        ),
        AnimalBirthField(
          value: _birth,
          onChanged: (v) => _changeInput(() => _birth = v),
          error: errors.contains('birthDate') ? l.animal_invalid : null,
          enabled: !state.registering,
        ),
        LsText(l.animal_capacity, size: 11, color: LivestockVisuals.secondary),
        if (state.capacity.value case final capacity?)
          LsText(
            l.ls_capacity_compact(capacity.activeAnimals, capacity.allowedAnimals, capacity.remaining),
            size: 11,
            color: LivestockVisuals.secondary,
          ),
        if (state.animalError case final error?) LsNotice(animalFailureText(l, error), error: true),
        if (state.animalError?.code == 'UNCERTAIN')
          LsAction(l.animal_acknowledge, onPressed: widget.vm.acknowledgeAnimalUncertainty),
        if (state.registering) LsLoading(l.ls_loading),
        LsAction(
          l.animal_save,
          actionKey: const ValueKey('animal_submit'),
          expand: true,
          primary: true,
          enabled: !state.registering && state.animalError?.code != 'UNCERTAIN',
          onPressed: () {
            setState(() => _attempted = true);
            widget.vm.createAnimal(_input);
          },
        ),
      ],
    );
  }

  Future<void> _addFarm(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final name = TextEditingController();
    final location = TextEditingController();
    await showLsModal(
      context: context,
      title: l.ls_add_farm,
      content: Column(
        children: [
          LsText(l.ls_farm_hint, size: 12, color: LivestockVisuals.secondary),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('farm_name'),
            controller: name,
            decoration: livestockInputDecoration(
              minHeight: 56,
              radius: 13,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            ).copyWith(
              labelText: l.ls_name,
              helperText: l.ls_name_help,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('farm_location'),
            controller: location,
            decoration: livestockInputDecoration(
              minHeight: 56,
              radius: 13,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            ).copyWith(
              labelText: l.ls_location,
              helperText: l.ls_location_help,
            ),
          ),
        ],
      ),
      actions: [
        LsAction(l.ls_cancel, onPressed: () => Navigator.of(context, rootNavigator: true).pop()),
        LsAction(
          l.ls_save,
          primary: true,
          onPressed: () async {
            await widget.vm.createFarm(name.text, location.text);
            if (!mounted) return;
            final created = widget.vm.uiState.createdFarm;
            if (created != null) {
              _changeInput(() => _farm = created.id);
              widget.vm.clearCreation();
            }
            if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
          },
        ),
      ],
    );
  }
}

class AnimalDetailScreen extends StatefulWidget {
  const AnimalDetailScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onRetry,
    this.onEdit,
    this.onDeactivate,
    this.onReloadMutation,
    this.onConsumeMutation,
    this.readOnly = false,
    this.observations,
    this.onHistory,
  });

  final LivestockState state;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback? onEdit;
  final ValueChanged<AnimalDetail>? onDeactivate;
  final VoidCallback? onReloadMutation;
  final VoidCallback? onConsumeMutation;
  final bool readOnly;
  final VoidCallback? onHistory;
  final Widget Function(String animalId)? observations;

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  BuildContext? _confirmation;

  @override
  void didUpdateWidget(covariant AnimalDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final dialog = _confirmation;
    if (dialog != null &&
        widget.state.mutation.completed == 'DEACTIVATE' &&
        oldWidget.state.mutation.completed != 'DEACTIVATE') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (dialog.mounted && ModalRoute.of(dialog)?.isCurrent == true) {
          Navigator.of(dialog).pop();
        }
      });
    }
  }

  Future<void> _confirmDeactivation(AnimalDetail animal) async {
    widget.onConsumeMutation?.call();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (dialog) {
        _confirmation = dialog;
        final mutation = dialog.watch<LivestockViewModel>().uiState.mutation;
        return PopScope(
          canPop: !mutation.busy,
          child: AnimalDeactivationDialog(
            animal: animal,
            mutation: mutation,
            onCancel: () => Navigator.of(dialog).pop(),
            onConfirm: () => widget.onDeactivate?.call(animal),
          ),
        );
      },
    );
    _confirmation = null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = widget.state;
    final animal = state.animalDetail.value;
    return AnimalPage(
          title: animal?.name?.trim().isNotEmpty == true ? animal!.name! : (animal?.code ?? l.animal_detail),
          subtitle: animal == null ? null : '${animal.code} · ${animal.species}',
          centered: true,
          busy: state.mutation.busy,
          onBack: widget.onBack,
          actions: animal != null && !widget.readOnly && widget.onEdit != null && widget.onDeactivate != null
              ? PopupMenuButton<String>(
                  key: const ValueKey('animal_options'),
                  enabled: !state.mutation.busy,
                  tooltip: l.animal_more,
                  position: PopupMenuPosition.under,
                  offset: const Offset(0, -4),
                  shape: LivestockVisuals.menuShape,
                  color: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  elevation: 8,
                  menuPadding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 152, maxWidth: 216),
                  onSelected: (value) {
                    if (value == 'edit') widget.onEdit?.call();
                    if (value == 'deactivate') _confirmDeactivation(animal);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      key: const ValueKey('animal_edit'),
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(children: [
                        const SvgIcon('animal_edit_official', size: 16),
                        const SizedBox(width: 10),
                        Flexible(child: LsText(l.animal_edit, size: 10)),
                      ]),
                    ),
                    const PopupMenuDivider(height: 1, color: LivestockVisuals.border),
                    PopupMenuItem(
                      value: 'deactivate',
                      key: const ValueKey('animal_deactivate'),
                      enabled: animal.status == AnimalStatus.ACTIVO,
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Row(children: [
                        const SvgIcon('animal_deactivate_official', size: 16),
                        const SizedBox(width: 10),
                        Flexible(child: LsText(l.animal_deactivate, size: 10, color: LivestockVisuals.destructive)),
                      ]),
                    ),
                  ],
                  icon: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(11)),
                    alignment: Alignment.center,
                    child: const SvgIcon('animal_more_official', size: 20),
                  ),
                )
              : null,
          children: [
            if (state.mutation.error case final error?)
              LsNotice(animalMutationFailureText(l, error), error: true),
            if (state.mutation.error != null && widget.onReloadMutation != null)
              LsAction(l.animal_reload, onPressed: widget.onReloadMutation),
            if (state.mutation.completed == 'DEACTIVATE') LsNotice(l.animal_deactivated),
            if (state.animalDetail.loading) LsLoading(l.ls_loading),
            if (state.animalDetailError case final error?) ...[
              LsNotice(animalFailureText(l, error), error: true),
              LsAction(l.ls_retry, onPressed: widget.onRetry),
            ],
            if (animal != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: LivestockVisuals.border),
                ),
                child: Row(
                  children: [
                    AnimalSpeciesImage(animal.species, photoUrl: animal.photoUrl),
                    const SizedBox(width: 15),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: animalStatusColors(animal.status).background,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: LsText(
                            statusBadge(l, animal.status),
                            size: 12,
                            bold: true,
                            color: animalStatusColors(animal.status).foreground,
                          ),
                        ),
                        const SizedBox(height: 7),
                        LsText(animal.farmName, size: 12, color: LivestockVisuals.secondary),
                      ],
                    )),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: LsText(l.animal_general, bold: true),
              ),
              _generalGrid(context, animal),
              if (widget.observations != null) widget.observations!(animal.id),
              if (widget.onHistory != null) LsAction(l.care_history, onPressed: widget.onHistory),
            ],
          ],
    );
  }

  Widget _generalGrid(BuildContext context, AnimalDetail animal) {
    final l = AppLocalizations.of(context);
    final sex = switch (animal.sex) {
      AnimalSex.MACHO => l.animal_male,
      AnimalSex.HEMBRA => l.animal_female,
      AnimalSex.DESCONOCIDO => l.animal_unspecified,
    };
    final fields = [
      (l.animal_species, animal.species),
      (l.animal_sex, sex),
      (l.animal_breed_label, animal.breed),
      (l.animal_birth_label, animal.birthDate),
    ];
    return Container(
      key: const ValueKey('animal_general_grid'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LivestockVisuals.border),
      ),
      child: Column(
        children: [
          for (var row = 0; row < 2; row++)
            Container(
              decoration: BoxDecoration(
                border: row == 0 ? const Border(bottom: BorderSide(color: LivestockVisuals.border)) : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var column = 0; column < 2; column++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LsText(fields[row * 2 + column].$1, size: 10, color: LivestockVisuals.secondary),
                            LsText(
                              (fields[row * 2 + column].$2?.trim().isNotEmpty ?? false)
                                  ? fields[row * 2 + column].$2!
                                  : l.animal_unknown,
                              size: 11,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class AnimalEditScreen extends StatefulWidget {
  const AnimalEditScreen({
    super.key,
    required this.state,
    required this.vm,
    required this.onBack,
    required this.onSaved,
  });

  final LivestockState state;
  final LivestockViewModel vm;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<AnimalEditScreen> createState() => _AnimalEditScreenState();
}

class _AnimalEditScreenState extends State<AnimalEditScreen> {
  AnimalEdit? _draft;
  String? _forVersion;
  bool _attempted = false;
  bool _saved = false;

  @override
  void didUpdateWidget(covariant AnimalEditScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.mutation.completed == 'EDIT' && !_saved) {
      _saved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSaved();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = widget.state;
    final animal = state.animalDetail.value;
    if (animal == null) {
      return AnimalPage(
        title: l.animal_edit,
        onBack: widget.onBack,
        children: [
          if (state.animalDetail.loading) LsLoading(l.ls_loading),
          if (state.animalDetailError case final error?) ...[
            LsNotice(animalFailureText(l, error), error: true),
            LsAction(
              l.ls_retry,
              onPressed: () {
                final id = state.animalDetailId;
                if (id != null) widget.vm.reloadMutation(id);
              },
            ),
          ],
        ],
      );
    }
    if (_forVersion != '${animal.id}:${animal.version}') {
      _forVersion = '${animal.id}:${animal.version}';
      _draft = AnimalEdit.from(animal);
    }
    final draft = _draft!;
    final errors = _attempted ? animalEditErrors(animal, draft) : const <String>{};
    final busy = state.mutation.busy;
    final blocked = const {'UNCERTAIN', 'ANIMAL_VERSION_CONFLICT'}.contains(state.mutation.error?.code);
    final sexes = [
      (AnimalSex.MACHO.name, l.animal_male),
      (AnimalSex.HEMBRA.name, l.animal_female),
      (AnimalSex.DESCONOCIDO.name, l.animal_unspecified),
    ];
    return AnimalPage(
      title: l.animal_edit,
      busy: busy,
      onBack: widget.onBack,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: LivestockVisuals.border),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final image = AnimalSpeciesImage(animal.species, photoUrl: animal.photoUrl, edge: 83);
              final take = _PhotoAction(
                label: l.animal_take_photo,
                icon: const SvgIcon('animal_edit_camera_official', size: 16),
              );
              final upload = _PhotoAction(
                label: l.animal_upload_photo,
                icon: const SvgIcon('animal_edit_upload_official', width: 13, height: 10),
              );
              final labelWidth = MediaQuery.textScalerOf(context).scale(62);
              final actions = Row(
                spacing: 8,
                children: [Expanded(child: take), Expanded(child: upload)],
              );
              if (constraints.maxWidth < 83 + 16 + 2 * (labelWidth + 29)) {
                return Column(spacing: 8, children: [image, actions]);
              }
              return Row(spacing: 8, children: [image, Expanded(child: actions)]);
            },
          ),
        ),
        AnimalField(
          value: draft.code,
          onChanged: (v) => setState(() => _draft = AnimalEdit(
            code: v,
            speciesId: draft.speciesId,
            sex: draft.sex,
            name: draft.name,
            breed: draft.breed,
            birthDate: draft.birthDate,
            photoUrl: draft.photoUrl,
            version: draft.version,
          )),
          label: l.animal_edit_code,
          help: '',
          tag: 'animal_edit_code',
          errorText: errors.contains('code') ? l.animal_invalid : null,
          enabled: !busy,
        ),
        Row(
          children: [
            Expanded(
              child: AnimalSelect(
                label: l.animal_species,
                value: state.species.value?.where((s) => s.id == draft.speciesId).firstOrNull?.name ?? animal.species,
                choices: [for (final species in state.species.value ?? const []) (species.id, species.name)],
                enabled: !busy,
                tag: 'animal_edit_species',
                onSelect: (value) => setState(() => _draft = AnimalEdit(
                  code: draft.code,
                  speciesId: value,
                  sex: draft.sex,
                  name: draft.name,
                  breed: draft.breed,
                  birthDate: draft.birthDate,
                  photoUrl: draft.photoUrl,
                  version: draft.version,
                )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnimalSelect(
                label: l.animal_sex,
                value: sexes.firstWhere((entry) => entry.$1 == draft.sex.name).$2,
                choices: sexes,
                enabled: !busy,
                tag: 'animal_edit_sex',
                onSelect: (value) => setState(() => _draft = AnimalEdit(
                  code: draft.code,
                  speciesId: draft.speciesId,
                  sex: AnimalSex.values.firstWhere((entry) => entry.name == value),
                  name: draft.name,
                  breed: draft.breed,
                  birthDate: draft.birthDate,
                  photoUrl: draft.photoUrl,
                  version: draft.version,
                )),
              ),
            ),
          ],
        ),
        AnimalField(
          value: draft.name ?? '',
          onChanged: (v) => setState(() => _draft = AnimalEdit(
            code: draft.code,
            speciesId: draft.speciesId,
            sex: draft.sex,
            name: v.isEmpty ? null : v,
            breed: draft.breed,
            birthDate: draft.birthDate,
            photoUrl: draft.photoUrl,
            version: draft.version,
          )),
          label: l.animal_name,
          help: '',
          tag: 'animal_edit_name',
          errorText: errors.contains('name') ? l.animal_invalid : null,
          enabled: !busy,
        ),
        AnimalField(
          value: draft.breed ?? '',
          onChanged: (v) => setState(() => _draft = AnimalEdit(
            code: draft.code,
            speciesId: draft.speciesId,
            sex: draft.sex,
            name: draft.name,
            breed: v.isEmpty ? null : v,
            birthDate: draft.birthDate,
            photoUrl: draft.photoUrl,
            version: draft.version,
          )),
          label: l.animal_breed,
          help: '',
          tag: 'animal_edit_breed',
          errorText: errors.contains('breed') ? l.animal_invalid : null,
          enabled: !busy,
        ),
        AnimalBirthField(
          value: draft.birthDate ?? '',
          onChanged: (v) => setState(() => _draft = AnimalEdit(
            code: draft.code,
            speciesId: draft.speciesId,
            sex: draft.sex,
            name: draft.name,
            breed: draft.breed,
            birthDate: v.isEmpty ? null : v,
            photoUrl: draft.photoUrl,
            version: draft.version,
          )),
          error: errors.contains('birthDate') ? l.animal_invalid : null,
          enabled: !busy,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(color: vetShortcutBackground, borderRadius: BorderRadius.circular(13)),
          child: Row(
            children: [
              const SvgIcon('animal_edit_info_official', size: 20),
              const SizedBox(width: 9),
              Expanded(child: LsText(l.animal_code_unique, size: 10, color: LivestockVisuals.secondary)),
            ],
          ),
        ),
        if (state.mutation.error case final error?)
          LsNotice(animalMutationFailureText(l, error), error: true),
        if (blocked)
          LsAction(
            l.animal_reload,
            actionKey: const ValueKey('animal_reload'),
            onPressed: () => widget.vm.reloadMutation(animal.id),
          ),
        if (busy) LsLoading(l.ls_saving),
        LsAction(
          l.animal_save_changes,
          actionKey: const ValueKey('animal_edit_submit'),
          expand: true,
          primary: true,
          enabled: !busy && !blocked,
          onPressed: () {
            setState(() => _attempted = true);
            widget.vm.updateAnimal(animal, draft);
          },
        ),
        LsText(l.animal_photo, size: 10, color: LivestockVisuals.secondary),
        LsText(l.animal_generation_unavailable, size: 10, color: LivestockVisuals.secondary),
        LsText(l.animal_preserved_farm(animal.farmName), size: 10, color: LivestockVisuals.secondary),
      ],
    );
  }
}

class _PhotoAction extends StatelessWidget {
  const _PhotoAction({required this.label, required this.icon});

  final String label;
  final Widget icon;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: null,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.all(5),
          disabledBackgroundColor: primaryGreenAccent.withValues(alpha: 0.45),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: poppinsStyle(fontSize: 10, height: 15, fontWeight: FontWeight.w700),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 3,
          children: [icon, Flexible(child: Text(label, textAlign: TextAlign.center))],
        ),
      );
}

class AnimalDeactivationDialog extends StatelessWidget {
  const AnimalDeactivationDialog({
    super.key,
    required this.animal,
    required this.mutation,
    required this.onCancel,
    required this.onConfirm,
  });

  final AnimalDetail animal;
  final AnimalMutation mutation;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = animal.name?.trim().isNotEmpty == true ? animal.name! : animal.code;
    final blocked = const {'UNCERTAIN', 'ANIMAL_VERSION_CONFLICT'}.contains(mutation.error?.code);
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.44),
      child: SafeArea(child: Center(
        child: GestureDetector(
          onTap: mutation.busy ? null : onCancel,
          child: Container(
            key: const ValueKey('animal_deactivation_scrim'),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(22),
            child: GestureDetector(
              onTap: () {},
              child: Container(
                key: const ValueKey('animal_deactivation_dialog'),
                width: 332,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: SingleChildScrollView(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.animal_deactivate_title(name),
                      textAlign: TextAlign.center,
                      style: poppinsStyle(fontSize: 15, height: 19.5, fontWeight: FontWeight.w700, color: primaryGreen),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.animal_deactivate_explanation,
                      textAlign: TextAlign.center,
                      style: poppinsStyle(fontSize: 10, height: 16.5, color: LivestockVisuals.secondary),
                    ),
                    if (mutation.error case final error?) ...[
                      const SizedBox(height: 10),
                      LsNotice(animalMutationFailureText(l, error), error: true),
                    ],
                    if (mutation.busy) LsLoading(l.ls_saving),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            key: const ValueKey('animal_confirm_deactivate'),
                            onPressed: mutation.busy || blocked ? null : onConfirm,
                            style: FilledButton.styleFrom(
                              backgroundColor: LivestockVisuals.errorBackground,
                              foregroundColor: LivestockVisuals.destructive,
                              padding: const EdgeInsets.all(8),
                              minimumSize: const Size(0, 42),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(
                              l.animal_deactivate,
                              style: poppinsStyle(fontSize: 12, fontWeight: FontWeight.w700, color: LivestockVisuals.destructive),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: OutlinedButton(
                            key: const ValueKey('animal_cancel_deactivate'),
                            onPressed: mutation.busy ? null : onCancel,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: primaryGreenAccent),
                              padding: const EdgeInsets.all(8),
                              minimumSize: const Size(0, 42),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(
                              l.ls_cancel,
                              style: poppinsStyle(fontSize: 12, fontWeight: FontWeight.w700, color: primaryGreen),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )),
              ),
            ),
          ),
        ),
      )),
    );
  }
}
