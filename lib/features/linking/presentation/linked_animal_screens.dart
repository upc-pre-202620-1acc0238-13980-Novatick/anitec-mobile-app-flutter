import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../livestock/domain/livestock_repository.dart';
import '../../livestock/presentation/animal_screens.dart';
import '../../livestock/presentation/livestock_view_model.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../../livestock/presentation/observation_screens.dart';
import '../domain/linking_repository.dart';
import 'care_screens.dart';
import 'linking_screens.dart';
import 'linking_view_model.dart';
import 'vet_home_screen.dart';

class LinkedAnimalsScreen extends StatefulWidget {
  const LinkedAnimalsScreen({
    super.key,
    required this.farmerId,
    required this.onBack,
    required this.onAnimal,
  });

  final String farmerId;
  final VoidCallback onBack;
  final ValueChanged<String> onAnimal;

  @override
  State<LinkedAnimalsScreen> createState() => _LinkedAnimalsScreenState();
}

class _LinkedAnimalsScreenState extends State<LinkedAnimalsScreen> {
  String _search = '';
  String? _species;
  String? _farm;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<LinkingViewModel>().readAnimals(widget.farmerId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<LinkingViewModel>();
    final state = vm.state;
    final read = state.farmerContext == widget.farmerId ? state.animals : const LinkRead<Inventory>(loading: true);
    final farmerName =
        state.farmers.value?.where((farmer) => farmer.id == widget.farmerId).firstOrNull?.name ?? l.lk_farmer_sub;
    return AnimalPage(
      title: l.lk_their_animals,
      onBack: widget.onBack,
      subtitle: farmerName,
      children: [
        LsSearch(
          value: _search,
          onChanged: (value) => setState(() => _search = value),
        ),
        const SizedBox(height: 8),
        if (read.loading) LsLoading(l.lk_loading),
        if (read.error != null) ...[
          LinkError(read.error!),
          LsAction(l.lk_reload, onPressed: () => vm.readAnimals(widget.farmerId)),
        ],
        if (read.value case final inventory?) ...[
          Builder(
            builder: (context) {
              final farm = _farm != null && inventory.farmNames.containsKey(_farm) ? _farm : null;
              final seenSpecies = <String>{};
              final speciesList = inventory.content.where((animal) => seenSpecies.add(animal.speciesId)).toList();
              final found = filterLinkedAnimals(
                inventory.content,
                search: _search,
                speciesId: _species,
                farmId: farm,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimalSelect(
                    label: l.lk_filter_farm,
                    value: farm == null ? l.lk_all_farms : inventory.farmNames[farm]!,
                    choices: [
                      ('', l.lk_all_farms),
                      for (final entry in inventory.farmNames.entries) (entry.key, entry.value),
                    ],
                    enabled: true,
                    tag: 'linked_farm_filter',
                    onSelect: (value) => setState(() => _farm = value.isEmpty ? null : value),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SpeciesChip(
                          label: l.lk_all_species,
                          selected: _species == null,
                          onTap: () => setState(() => _species = null),
                        ),
                        for (final species in speciesList)
                          _SpeciesChip(
                            label: species.species,
                            selected: _species == species.speciesId,
                            onTap: () => setState(() => _species = species.speciesId),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  LsText(l.ls_result_count(found.length), size: 11, color: neutralSlate),
                  const SizedBox(height: 6),
                  if (found.isEmpty) LsNotice(l.lk_no_animals),
                  for (final animal in found)
                    GestureDetector(
                      key: ValueKey('linked_animal_${animal.id}'),
                      onTap: () => widget.onAnimal(animal.id),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 72),
                        margin: const EdgeInsets.only(bottom: 8),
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
                              decoration: BoxDecoration(
                                color: LivestockVisuals.mint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: SvgIcon(livestockSpeciesIcon(animal.species), size: 29),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LsText(animal.name ?? animal.code, size: 13, bold: true),
                                  LsText(
                                    '${animal.code} - ${animal.species} · ${inventory.farmNames[animal.farmId] ?? ''}',
                                    size: 10,
                                    color: neutralSlate,
                                  ),
                                ],
                              ),
                            ),
                            const SvgIcon('ls_chevron_official', width: 8.25, height: 14.5),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _SpeciesChip extends StatelessWidget {
  const _SpeciesChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 7),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? primaryGreenMedium : LivestockVisuals.pale,
              borderRadius: BorderRadius.circular(20),
            ),
            child: LsText(
              label,
              size: 10,
              color: selected ? Colors.white : neutralSlate,
            ),
          ),
        ),
      );
}

class LinkedAnimalDetailScreen extends StatefulWidget {
  const LinkedAnimalDetailScreen({
    super.key,
    required this.farmerId,
    required this.animalId,
    required this.onBack,
    this.onAllObservations,
    this.onSchedule,
    this.onRegisterCare,
    this.onCare,
    this.onHistory,
  });

  final String farmerId;
  final String animalId;
  final VoidCallback onBack;
  final VoidCallback? onAllObservations;
  final VoidCallback? onSchedule;
  final VoidCallback? onRegisterCare;
  final ValueChanged<String>? onCare;
  final VoidCallback? onHistory;

  @override
  State<LinkedAnimalDetailScreen> createState() => _LinkedAnimalDetailScreenState();
}

class _LinkedAnimalDetailScreenState extends State<LinkedAnimalDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<LinkingViewModel>();
      vm.readAnimal(widget.farmerId, widget.animalId);
      vm.readObservations(widget.farmerId, widget.animalId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<LinkingViewModel>();
    final state = vm.state;
    final read = state.farmerContext == widget.farmerId && state.animalId == widget.animalId
        ? state.animal
        : const LinkRead<AnimalDetail>(loading: true);
    final observations = state.farmerContext == widget.farmerId && state.observationAnimalId == widget.animalId
        ? state.observations
        : const LinkRead<List<AnimalObservation>>(loading: true);
    final animal = read.value;
    final colors = animal == null ? null : animalStatusColors(animal.status);
    return AnimalPage(
      title: animal?.name ?? animal?.code ?? l.care_animal,
      onBack: widget.onBack,
      subtitle: read.failed ? l.lk_error : null,
      children: [
        if (read.loading) LsLoading(l.lk_loading),
        if (read.error != null) ...[
          LinkError(read.error!),
          LsAction(
            l.lk_reload,
            onPressed: () => vm.readAnimal(widget.farmerId, widget.animalId),
          ),
        ],
        if (animal != null) ...[
          Row(
            children: [
              AnimalSpeciesImage(animal.species, photoUrl: animal.photoUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LsText(animal.code, size: 12, color: neutralSlate),
                    LsText(animal.species, size: 15, bold: true),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colors!.background,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: LsText(statusBadge(l, animal.status), size: 10, bold: true, color: colors.foreground),
                        ),
                        const SizedBox(width: 6),
                        LsText(l.lk_access_active, size: 9, color: primaryGreen),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: LivestockVisuals.border),
            ),
            child: Column(
              children: [
                _InfoRow(icon: 'link_farm_official', label: l.ls_location, value: animal.farmName),
                const Divider(height: 1, color: LivestockVisuals.border),
                _InfoRow(
                  icon: 'ic_cow',
                  label: l.animal_sex,
                  value: animal.sex.name,
                ),
                const Divider(height: 1, color: LivestockVisuals.border),
                _InfoRow(
                  icon: 'ic_calendar',
                  label: l.animal_birth_label,
                  value: animal.birthDate ?? '—',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ReadOnlyObservationSection(
            value: ReadState(
              value: observations.value,
              loading: observations.loading,
              failed: observations.failed,
            ),
            onRetry: () => vm.readObservations(widget.farmerId, widget.animalId),
            onAll: widget.onAllObservations ?? () {},
          ),
          const SizedBox(height: 10),
          LatestCareSection(
            animal: animal,
            onCare: widget.onCare ?? (_) {},
            onHistory: widget.onHistory ?? () {},
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: VeterinaryShortcut(
                  label: l.lk_schedule,
                  icon: 'link_schedule_official',
                  tag: 'vet_schedule_unavailable',
                  available: widget.onSchedule != null,
                  onTap: widget.onSchedule,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VeterinaryShortcut(
                  label: l.lk_record_care,
                  icon: 'link_attention_official',
                  tag: 'vet_care_unavailable',
                  available: widget.onRegisterCare != null,
                  onTap: widget.onRegisterCare,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(width: 24, child: SvgIcon(icon, size: 21)),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LsText(label, size: 10, color: neutralSlate),
                  LsText(value, size: 11, bold: true, color: primaryGreen),
                ],
              ),
            ),
          ],
        ),
      );
}

class LinkedObservationsScreen extends StatefulWidget {
  const LinkedObservationsScreen({
    super.key,
    required this.farmerId,
    required this.animalId,
    required this.onBack,
  });

  final String farmerId;
  final String animalId;
  final VoidCallback onBack;

  @override
  State<LinkedObservationsScreen> createState() => _LinkedObservationsScreenState();
}

class _LinkedObservationsScreenState extends State<LinkedObservationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<LinkingViewModel>().readObservations(widget.farmerId, widget.animalId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LinkingViewModel>().state;
    final read = state.farmerContext == widget.farmerId && state.observationAnimalId == widget.animalId
        ? state.observations
        : const LinkRead<List<AnimalObservation>>(loading: true);
    return ReadOnlyObservationList(
      value: ReadState(
        value: read.value,
        loading: read.loading,
        failed: read.failed,
      ),
      onRetry: () => context.read<LinkingViewModel>().readObservations(widget.farmerId, widget.animalId),
      onBack: widget.onBack,
    );
  }
}
