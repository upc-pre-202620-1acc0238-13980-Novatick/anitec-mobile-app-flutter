import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../domain/livestock_repository.dart';
import 'livestock_view_model.dart';
import 'livestock_visuals.dart';

class RancherHomeScreen extends StatelessWidget {
  const RancherHomeScreen({
    super.key,
    required this.profileName,
    required this.profileInitials,
    required this.children,
  });

  final String profileName;
  final String profileInitials;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            HeaderShape(
              clipper: const RancherHeaderClipper(),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 234),
                alignment: Alignment.topCenter,
                color: primaryGreenAccent,
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 32 + MediaQuery.paddingOf(context).top,
                  bottom: 34,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.ls_my_farm,
                            style: poppinsStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.ls_greeting(profileName),
                            style: poppinsStyle(
                              fontSize: 28,
                              height: 32,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.ls_subtitle,
                            style: poppinsStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.95),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 49,
                      height: 49,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(
                        profileInitials,
                        style: poppinsStyle(fontSize: 20, fontWeight: FontWeight.w700, color: primaryGreen),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final child in children) ...[
                    child,
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LivestockHomeSummary extends StatelessWidget {
  const LivestockHomeSummary({
    super.key,
    required this.value,
    required this.onInventory,
    this.onRetry,
    this.onRegister,
    this.onInvite,
    this.visitsContent,
    this.recentContent,
  });

  final ReadState<Capacity> value;
  final VoidCallback onInventory;
  final VoidCallback? onRetry;
  final VoidCallback? onRegister;
  final VoidCallback? onInvite;
  final Widget? visitsContent;
  final Widget? recentContent;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final capacity = value.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (capacity != null)
          Row(
            children: [
              Expanded(
                child: _Metric(
                  value: capacity.activeAnimals,
                  label: l.ls_metric_active,
                  icon: 'ic_cow',
                  tag: 'home_inventory_active',
                  onTap: onInventory,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  value: capacity.remaining,
                  label: l.ls_metric_remaining,
                  icon: 'ic_plus',
                  onTap: onInventory,
                ),
              ),
            ],
          ),
        if (value.loading) LsLoading(l.ls_loading),
        if (value.failed) ...[
          LsNotice(l.ls_partial_error, error: true),
          LsReadIssue(l.ls_capacity_error, stale: value.stale, onRetry: onRetry ?? () {}),
        ],
        const SizedBox(height: 16),
        _HomeSections(
          onRegister: onRegister,
          onInvite: onInvite,
          visitsContent: visitsContent,
          recentContent: recentContent,
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.value,
    required this.label,
    required this.icon,
    required this.onTap,
    this.tag,
  });

  final int value;
  final String label;
  final String icon;
  final VoidCallback onTap;
  final String? tag;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 97),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEDF2EF)),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6)],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(10)),
                alignment: Alignment.center,
                child: SvgIcon(icon, size: 26, color: primaryGreen),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LsText('$value', size: 24, bold: true, modifier: tag == null ? null : ValueKey(tag)),
                    LsText(label, size: 11, color: LivestockVisuals.secondary),
                  ],
                ),
              ),
              const SvgIcon('ls_chevron_official', width: 8.25, height: 14.5),
            ],
          ),
        ),
      );
}

class _HomeSections extends StatelessWidget {
  const _HomeSections({this.onRegister, this.onInvite, this.visitsContent, this.recentContent});

  final VoidCallback? onRegister;
  final VoidCallback? onInvite;
  final Widget? visitsContent;
  final Widget? recentContent;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LsText(l.ls_quick_actions, bold: true),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                label: l.ls_register_short,
                icon: 'ls_plus_official',
                onTap: onRegister,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                label: l.ls_invite_vet,
                icon: 'ls_mail_official',
                onTap: onInvite,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (visitsContent != null)
          visitsContent!
        else ...[
          Row(
            children: [
              Expanded(child: LsText(l.ls_upcoming_visits, bold: true)),
              TextButton(
                onPressed: null,
                child: LsText(l.ls_view_visits, size: 11, bold: true, color: neutralSlate),
              ),
            ],
          ),
          _ClinicalPlaceholder(icon: 'ic_calendar', label: l.ls_visits_neutral),
        ],
        const SizedBox(height: 16),
        if (recentContent != null)
          recentContent!
        else ...[
          LsText(l.ls_recent_indications, bold: true),
          const SizedBox(height: 10),
          _ClinicalPlaceholder(icon: 'ls_document_official', label: l.ls_indications_neutral),
        ],
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.label, required this.icon, this.onTap});

  final String label;
  final String icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: vetShortcutBackground,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: LivestockVisuals.mint),
          ),
          child: Row(
            children: [
              Container(
                width: 33,
                height: 33,
                decoration: BoxDecoration(color: primaryGreenAccent, borderRadius: BorderRadius.circular(11)),
                alignment: Alignment.center,
                child: SvgIcon(icon, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(child: LsText(label, size: 11, bold: true)),
            ],
          ),
        ),
      );
}

class _ClinicalPlaceholder extends StatelessWidget {
  const _ClinicalPlaceholder({required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            SvgIcon(icon, size: 28, color: neutralSlate),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: poppinsStyle(fontSize: 12, color: neutralSlate),
            ),
          ],
        ),
      );
}

class LivestockInventoryScreen extends StatefulWidget {
  const LivestockInventoryScreen({
    super.key,
    required this.state,
    required this.vm,
    required this.onRegister,
    required this.onAnimal,
  });

  final LivestockState state;
  final LivestockViewModel vm;
  final VoidCallback onRegister;
  final ValueChanged<String> onAnimal;

  @override
  State<LivestockInventoryScreen> createState() => _LivestockInventoryScreenState();
}

class _LivestockInventoryScreenState extends State<LivestockInventoryScreen> {

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = widget.state;
    final statuses = [
      (l.ls_all, null),
      for (final status in AnimalStatus.values) (statusName(l, status), status.name),
    ];
    final selectedStatus = statuses.firstWhere((entry) => entry.$2 == state.filter.status?.name);
    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CattleHeaderBand(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.ls_inventory,
                              key: const ValueKey('livestock_title'),
                              style: poppinsStyle(
                                fontSize: 24,
                                height: 26,
                                fontWeight: FontWeight.w700,
                                color: primaryGreen,
                              ),
                            ),
                            if (state.inventory.value case final inventory?)
                              LsText(
                                (state.filter.farmId == null
                                        ? l.ls_active_global_count(inventory.totalActive)
                                        : l.ls_active_farm_count(inventory.totalActive)),
                                size: 12,
                                color: LivestockVisuals.secondary,
                              ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          widget.vm.refreshFoundation();
                          widget.vm.filter(state.filter);
                        },
                        child: LsText(l.ls_refresh, size: 11, color: primaryGreen, bold: true),
                      ),
                    ],
                  ),
                  if (state.capacity.failed ||
                      state.farms.failed ||
                      state.species.failed ||
                      state.selectedFarm.failed ||
                      state.inventory.failed)
                    LsNotice(l.ls_partial_error, error: true),
                  if (state.capacity.value case final capacity?)
                    LsText(
                      l.ls_capacity_compact(capacity.activeAnimals, capacity.allowedAnimals, capacity.remaining),
                      size: 11,
                      color: LivestockVisuals.secondary,
                    ),
                  if (state.capacity.failed)
                    LsReadIssue(
                      l.ls_capacity_error,
                      stale: state.capacity.stale,
                      onRetry: widget.vm.refreshFoundation,
                    ),
                  LsSearch(value: state.filter.search, onChanged: (value) {
                    widget.vm.filter(state.filter.copyWith(search: value), debounce: true);
                  }),
                  LsAction(
                    l.ls_register_animal,
                    expand: true,
                    primary: true,
                    icon: 'ls_plus_official',
                    onPressed: widget.onRegister,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _Choice(
                          label: state.farms.value?.where((f) => f.id == state.filter.farmId).firstOrNull?.name ??
                              (state.filter.farmId == null ? l.ls_all_farms : l.ls_selected_farm),
                          tag: 'farm_filter',
                          choices: [
                            (l.ls_all_farms, null),
                            for (final farm in state.farms.value ?? const []) (farm.name, farm.id),
                          ],
                          onSelected: widget.vm.selectFarm,
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextButton(
                        key: const ValueKey('my_farms'),
                        onPressed: () => _showFarmsDialog(context),
                        child: LsText(l.ls_farms, size: 12, bold: true, color: primaryGreen),
                      ),
                    ],
                  ),
                  if (state.farms.loading || state.species.loading || state.selectedFarm.loading)
                    LsLoading(l.ls_loading),
                  if (state.farms.failed)
                    LsReadIssue(l.ls_farms_error, stale: state.farms.stale, onRetry: widget.vm.refreshFoundation),
                  if (state.species.failed)
                    LsReadIssue(l.ls_species_error, stale: state.species.stale, onRetry: widget.vm.refreshFoundation),
                  if (state.selectedFarm.failed)
                    LsReadIssue(
                      l.ls_farm_error,
                      stale: state.selectedFarm.stale,
                      onRetry: () => widget.vm.selectFarm(state.filter.farmId),
                    ),
                  if (state.farms.value?.isEmpty == true) LsNotice(l.ls_no_farms),
                  if (state.selectedFarm.value case final farm?)
                    LsText(
                      farm.location?.trim().isNotEmpty == true ? farm.location! : l.ls_no_location,
                      size: 11,
                      color: LivestockVisuals.secondary,
                    ),
                  SingleChildScrollView(
                    key: const ValueKey('species_filters'),
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SpeciesChip(
                          label: l.ls_all_species,
                          selected: state.filter.species == null,
                          tag: 'species_all',
                          onTap: () => widget.vm.filter(state.filter.copyWith(clearSpecies: true)),
                        ),
                        for (final species in state.species.value ?? const [])
                          _SpeciesChip(
                            label: species.name,
                            selected: state.filter.species == species.id,
                            tag: 'species_${species.id}',
                            onTap: () => widget.vm.filter(state.filter.copyWith(species: species.id)),
                          ),
                      ],
                    ),
                  ),
                  if (state.species.value?.isEmpty == true) LsNotice(l.ls_no_species),
                  Row(
                    children: [
                      Expanded(
                        child: _Choice(
                          label: selectedStatus.$1,
                          tag: 'status_filter',
                          choices: statuses,
                          onSelected: (value) => widget.vm.filter(
                            state.filter.copyWith(
                              status: value == null ? null : AnimalStatus.values.firstWhere((s) => s.name == value),
                              clearStatus: value == null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (state.inventory.value case final inventory?)
                        LsText(l.ls_result_count(inventory.content.length), size: 11, color: LivestockVisuals.secondary),
                    ],
                  ),
                  if (state.inventory.loading) LsLoading(l.ls_loading_inventory),
                  if (state.inventory.failed)
                    LsReadIssue(
                      l.ls_inventory_error,
                      stale: state.inventory.stale,
                      onRetry: () => widget.vm.filter(state.filter),
                    ),
                  if (state.inventory.value case final inventory?) ...[
                    if (inventory.content.isEmpty) ...[
                      _emptyInventory(context, state),
                    ] else
                      for (final animal in inventory.content) ...[
                        _AnimalRow(
                          animal: animal,
                          speciesName: state.species.value
                                  ?.where((species) => species.id == animal.speciesId)
                                  .firstOrNull
                                  ?.name ??
                              animal.species,
                          onTap: () => widget.onAnimal(animal.id),
                        ),
                      ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFarmsDialog(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final state = widget.state;
    await showLsModal(
      context: context,
      title: l.ls_farms,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.farms.loading) LsLoading(l.ls_loading),
          if (state.farms.failed) LsNotice(l.ls_error, error: true),
          if (state.farms.value?.isEmpty == true) LsEmpty(l.ls_no_farms, l.ls_farm_hint),
          for (final farm in state.farms.value ?? const <Farm>[]) ...[
            InkWell(
              key: ValueKey('farm_${farm.id}'),
              onTap: () {
                widget.vm.selectFarm(farm.id);
                Navigator.of(context, rootNavigator: true).pop();
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: state.filter.farmId == farm.id ? LivestockVisuals.mint : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: LivestockVisuals.border),
                ),
                child: Row(
                  children: [
                    const SvgIcon('ic_farm', size: 24, color: primaryGreen),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LsText(farm.name, bold: true),
                          LsText(
                            farm.location?.trim().isNotEmpty == true ? farm.location! : l.ls_no_location,
                            size: 11,
                            color: LivestockVisuals.secondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        LsAction(l.ls_close, onPressed: () => Navigator.of(context, rootNavigator: true).pop()),
        LsAction(l.ls_add_farm, primary: true, onPressed: () => _createFarm(context)),
      ],
    );
  }

  Future<void> _createFarm(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final name = TextEditingController();
    final location = TextEditingController();
    await showLsModal(
      context: context,
      title: l.ls_add_farm,
      content: Column(
        children: [
          TextField(
            key: const ValueKey('farm_name'),
            controller: name,
            decoration: livestockInputDecoration(
              minHeight: 56,
              radius: 13,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            ).copyWith(labelText: l.ls_name, helperText: l.ls_name_help),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('farm_location'),
            controller: location,
            decoration: livestockInputDecoration(
              minHeight: 56,
              radius: 13,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            ).copyWith(labelText: l.ls_location, helperText: l.ls_location_help),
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
            if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
          },
        ),
      ],
    );
  }

  Widget _emptyInventory(BuildContext context, LivestockState state) {
    final l = AppLocalizations.of(context);
    final filtered = state.filter.search.trim().isNotEmpty ||
        state.filter.species != null ||
        state.filter.status != AnimalStatus.ACTIVO;
    return Column(
      children: [
        LsEmpty(
          filtered ? l.ls_no_results : l.ls_no_animals,
          filtered ? l.ls_empty_search_hint : l.ls_empty_inventory_hint,
        ),
        if (filtered)
          TextButton(
            onPressed: () => widget.vm.filter(InventoryFilter(farmId: state.filter.farmId)),
            child: LsText(l.ls_clear_filters, color: primaryGreen, bold: true),
          ),
      ],
    );
  }
}

class _Choice extends StatefulWidget {
  const _Choice({
    required this.label,
    required this.tag,
    required this.choices,
    required this.onSelected,
  });

  final String label;
  final String tag;
  final List<(String, String?)> choices;
  final ValueChanged<String?> onSelected;

  @override
  State<_Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<_Choice> {
  final _menu = MenuController();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: () {
      if (_menu.isOpen) _menu.close();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: MenuAnchor(
      controller: _menu,
      style: const MenuStyle(
        minimumSize: WidgetStatePropertyAll(Size(112, 0)),
        maximumSize: WidgetStatePropertyAll(Size(280, double.infinity)),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
        elevation: WidgetStatePropertyAll(3),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        )),
        backgroundColor: WidgetStatePropertyAll(Colors.white),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
      ),
      menuChildren: [
        for (final choice in widget.choices)
          MenuItemButton(
            onPressed: () => widget.onSelected(choice.$2),
            child: LsText(choice.$1, size: 12),
          ),
      ],
      builder: (context, controller, _) => InkWell(
        key: ValueKey(widget.tag),
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: LivestockVisuals.pale,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: LivestockVisuals.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: poppinsStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primaryGreen),
                ),
              ),
              const SizedBox(width: 6),
              const RotatedBox(quarterTurns: 1, child: SvgIcon('ls_chevron_official', width: 8.25, height: 14.5)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SpeciesChip extends StatelessWidget {
  const _SpeciesChip({
    required this.label,
    required this.selected,
    required this.tag,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final String tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 7),
        child: GestureDetector(
          key: ValueKey(tag),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF34C083) : LivestockVisuals.pale,
              borderRadius: BorderRadius.circular(20),
            ),
            child: LsText(
              label,
              size: 11,
              bold: true,
              color: selected ? Colors.white : LivestockVisuals.secondary,
            ),
          ),
        ),
      );
}

class _AnimalRow extends StatelessWidget {
  const _AnimalRow({required this.animal, required this.speciesName, required this.onTap});

  final AnimalSummary animal;
  final String speciesName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = animalStatusColors(animal.status);
    return GestureDetector(
      key: ValueKey('animal_${animal.id}'),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: LivestockVisuals.border),
        ),
        child: Row(
          children: [
            Container(
              width: 41,
              height: 41,
              decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: SvgIcon(livestockSpeciesIcon(speciesName), size: 29),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    animal.name?.trim().isNotEmpty == true ? animal.name! : animal.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${animal.code} - ${animal.species}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsStyle(fontSize: 11, color: LivestockVisuals.secondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(10)),
              child: LsText(statusBadge(l, animal.status), size: 10, bold: true, color: colors.foreground),
            ),
            const SizedBox(width: 10),
            const SvgIcon('ls_chevron_official', width: 8.25, height: 14.5),
          ],
        ),
      ),
    );
  }
}
