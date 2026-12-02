import 'package:flutter/foundation.dart';

import '../../auth/domain/auth_repository.dart';
import '../domain/livestock_repository.dart';

class ReadState<T> {
  const ReadState({this.value, this.loading = false, this.failed = false});

  final T? value;
  final bool loading;
  final bool failed;

  bool get stale => failed && value != null;

  ReadState<T> copyWith({bool? loading, bool? failed}) => ReadState<T>(
        value: value,
        loading: loading ?? this.loading,
        failed: failed ?? this.failed,
      );
}

class AnimalMutation {
  const AnimalMutation({this.busy = false, this.error, this.completed});

  final bool busy;
  final AuthFailure? error;
  final String? completed;
}

class LivestockState {
  const LivestockState({
    this.mutation = const AnimalMutation(),
    this.farms = const ReadState(),
    this.species = const ReadState(),
    this.capacity = const ReadState(),
    this.inventory = const ReadState(),
    this.filter = const InventoryFilter(),
    this.registering = false,
    this.animalError,
    this.createdAnimal,
    this.animalDetail = const ReadState(),
    this.animalDetailError,
    this.animalDetailId,
    this.selectedFarm = const ReadState(),
    this.saving = false,
    this.saveError,
    this.createdFarm,
  });

  final AnimalMutation mutation;
  final ReadState<List<Farm>> farms;
  final ReadState<List<Species>> species;
  final ReadState<Capacity> capacity;
  final ReadState<Inventory> inventory;
  final InventoryFilter filter;
  final bool registering;
  final AuthFailure? animalError;
  final AnimalSummary? createdAnimal;
  final ReadState<AnimalDetail> animalDetail;
  final AuthFailure? animalDetailError;
  final String? animalDetailId;
  final ReadState<Farm> selectedFarm;
  final bool saving;
  final String? saveError;
  final Farm? createdFarm;

  LivestockState copyWith({
    AnimalMutation? mutation,
    ReadState<List<Farm>>? farms,
    ReadState<List<Species>>? species,
    ReadState<Capacity>? capacity,
    ReadState<Inventory>? inventory,
    InventoryFilter? filter,
    bool? registering,
    AuthFailure? animalError,
    AnimalSummary? createdAnimal,
    ReadState<AnimalDetail>? animalDetail,
    AuthFailure? animalDetailError,
    String? animalDetailId,
    ReadState<Farm>? selectedFarm,
    bool? saving,
    String? saveError,
    Farm? createdFarm,
    bool clearAnimalError = false,
    bool clearCreatedAnimal = false,
    bool clearDetailError = false,
    bool clearSaveError = false,
    bool clearCreatedFarm = false,
  }) =>
      LivestockState(
        mutation: mutation ?? this.mutation,
        farms: farms ?? this.farms,
        species: species ?? this.species,
        capacity: capacity ?? this.capacity,
        inventory: inventory ?? this.inventory,
        filter: filter ?? this.filter,
        registering: registering ?? this.registering,
        animalError: clearAnimalError ? null : (animalError ?? this.animalError),
        createdAnimal: clearCreatedAnimal ? null : (createdAnimal ?? this.createdAnimal),
        animalDetail: animalDetail ?? this.animalDetail,
        animalDetailError: clearDetailError ? null : (animalDetailError ?? this.animalDetailError),
        animalDetailId: animalDetailId ?? this.animalDetailId,
        selectedFarm: selectedFarm ?? this.selectedFarm,
        saving: saving ?? this.saving,
        saveError: clearSaveError ? null : (saveError ?? this.saveError),
        createdFarm: clearCreatedFarm ? null : (createdFarm ?? this.createdFarm),
      );
}

class LivestockViewModel extends ChangeNotifier {
  LivestockViewModel(this._repository) : observations = AnimalObservationViewModel(_repository);

  final LivestockRepository _repository;
  final AnimalObservationViewModel observations;

  LivestockState _state = const LivestockState();
  LivestockState get uiState => _state;

  int _sequence = 0;
  int _foundationSequence = 0;
  Future<void>? _foundationRead;
  bool _foundationQueued = false;
  int _animalSequence = 0;
  int _farmSequence = 0;
  bool _closed = false;
  bool _localAnimalValidation = false;

  void _set(LivestockState value) {
    if (_closed) return;
    _state = value;
    notifyListeners();
  }

  void start() {
    refreshFoundation();
    filter(_state.filter);
  }

  Future<void> refreshFoundation({bool reloadAfterCurrent = false}) {
    if (_closed) return Future.value();
    final current = _foundationRead;
    if (current != null) {
      _foundationQueued |= reloadAfterCurrent;
      return current;
    }
    return _foundationRead = Future<void>.microtask(() async {
      try {
        do {
          _foundationQueued = false;
          if (!_closed) await _readFoundation();
        } while (_foundationQueued && !_closed);
      } finally {
        _foundationRead = null;
      }
    });
  }

  Future<void> _readFoundation() async {
    if (_closed) return;
    final ticket = ++_foundationSequence;
    _set(_state.copyWith(farms: _state.farms.copyWith(loading: true, failed: false)));
    try {
      final value = await _repository.farms();
      if (!_closed && ticket == _foundationSequence) _set(_state.copyWith(farms: ReadState(value: value)));
    } on AuthFailure catch (failure) {
      if (!_closed && ticket == _foundationSequence) {
        _set(_state.copyWith(
          farms: failure.status == 403 ? const ReadState(failed: true) : _state.farms.copyWith(loading: false, failed: true),
        ));
      }
    }

    _set(_state.copyWith(species: _state.species.copyWith(loading: true, failed: false)));
    try {
      final value = await _repository.species();
      if (!_closed && ticket == _foundationSequence) _set(_state.copyWith(species: ReadState(value: value)));
    } on AuthFailure catch (failure) {
      if (!_closed && ticket == _foundationSequence) {
        _set(_state.copyWith(
          species: failure.status == 403 ? const ReadState(failed: true) : _state.species.copyWith(loading: false, failed: true),
        ));
      }
    }

    _set(_state.copyWith(capacity: _state.capacity.copyWith(loading: true, failed: false)));
    try {
      final value = await _repository.capacity();
      if (!_closed && ticket == _foundationSequence) _set(_state.copyWith(capacity: ReadState(value: value)));
    } on AuthFailure catch (failure) {
      if (!_closed && ticket == _foundationSequence) {
        _set(_state.copyWith(
          capacity: failure.status == 403 ? const ReadState(failed: true) : _state.capacity.copyWith(loading: false, failed: true),
        ));
      }
    }
  }

  Future<void> filter(InventoryFilter value, {bool debounce = false, bool reloadAfterCurrent = false}) async {
    if (_closed) return;
    final before = _state.filter;
    final sameQuery = before.search == value.search &&
        before.farmId == value.farmId &&
        before.species == value.species &&
        before.status == value.status;
    if (sameQuery && _state.inventory.loading && !reloadAfterCurrent) return;
    final previous = sameQuery ? _state.inventory.value : null;
    final id = ++_sequence;
    _set(_state.copyWith(filter: value, inventory: ReadState(value: previous, loading: true)));
    if (debounce) await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_closed || id != _sequence) return;
    try {
      final inventory = await _repository.inventory(value);
      if (!_closed && id == _sequence) _set(_state.copyWith(inventory: ReadState(value: inventory)));
    } on AuthFailure catch (failure) {
      if (!_closed && id == _sequence) {
        final temporary = failure.problem == AuthProblem.network || failure.status >= 500;
        _set(_state.copyWith(inventory: ReadState(value: temporary ? previous : null, failed: true)));
      }
    }
  }

  Future<void> selectFarm(String? id) async {
    _set(_state.copyWith(selectedFarm: const ReadState()));
    await filter(_state.filter.copyWith(farmId: id, clearFarm: id == null));
    if (id == null || _closed) return;
    final ticket = ++_farmSequence;
    _set(_state.copyWith(selectedFarm: const ReadState(loading: true)));
    try {
      final value = await _repository.farm(id);
      if (!_closed && ticket == _farmSequence && _state.filter.farmId == id) {
        _set(_state.copyWith(selectedFarm: ReadState(value: value)));
      }
    } on AuthFailure {
      if (!_closed && ticket == _farmSequence && _state.filter.farmId == id) {
        _set(_state.copyWith(selectedFarm: const ReadState(failed: true), inventory: const ReadState(failed: true)));
      }
    }
  }

  Future<void> createFarm(String name, String? location) async {
    if (_closed || _state.saving) return;
    _set(_state.copyWith(saving: true, clearSaveError: true, clearCreatedFarm: true));
    try {
      final farm = await _repository.createFarm(name, location);
      if (_closed) return;
      final farms = (_state.farms.value ?? const <Farm>[]).where((entry) => entry.id != farm.id).toList()..add(farm);
      _set(_state.copyWith(saving: false, createdFarm: farm, farms: ReadState(value: farms)));
      await refreshFoundation(reloadAfterCurrent: true);
      await selectFarm(farm.id);
    } on AuthFailure catch (failure) {
      _set(_state.copyWith(
        saving: false,
        saveError: failure.problem == AuthProblem.network ? 'UNCERTAIN' : (failure.code ?? 'ERROR'),
      ));
    }
  }

  void beginAnimal() {
    if (!_state.registering && _state.animalError?.code != 'UNCERTAIN') {
      _set(_state.copyWith(clearAnimalError: true, clearCreatedAnimal: true));
    }
    refreshFoundation();
  }

  void clearCorrectedAnimalInputError(NewAnimal input) {
    if (_closed ||
        _state.registering ||
        !_localAnimalValidation ||
        animalInputErrors(input).isNotEmpty) {
      return;
    }
    _localAnimalValidation = false;
    _set(_state.copyWith(clearAnimalError: true));
  }

  void acknowledgeAnimalUncertainty() {
    if (!_state.registering) _set(_state.copyWith(clearAnimalError: true));
  }

  void consumeAnimal() => _set(_state.copyWith(clearCreatedAnimal: true));

  Future<void> createAnimal(NewAnimal input) async {
    if (_closed || _state.registering || _state.animalError?.code == 'UNCERTAIN') return;
    final errors = animalInputErrors(input);
    if (errors.isNotEmpty) {
      _localAnimalValidation = true;
      _set(_state.copyWith(
        animalError: AuthFailure(
          AuthProblem.server,
          status: 400,
          code: 'VALIDATION_ERROR',
          fields: errors.map((field) => MapEntry(field, 'invalid')).toList(),
        ),
      ));
      return;
    }
    _localAnimalValidation = false;
    _set(_state.copyWith(registering: true, clearAnimalError: true));
    var sent = false;
    try {
      final capacity = await _repository.capacity();
      if (_closed) return;
      _set(_state.copyWith(capacity: ReadState(value: capacity)));
      if (capacity.remaining == 0) {
        throw AuthFailure(AuthProblem.server, status: 409, code: 'INVENTORY_LIMIT_REACHED');
      }
      sent = true;
      final animal = await _repository.createAnimal(input);
      if (_closed) return;
      _set(_state.copyWith(registering: false, createdAnimal: animal));
      _set(_state.copyWith(filter: InventoryFilter(farmId: animal.farmId)));
      await refreshFoundation(reloadAfterCurrent: true);
      await selectFarm(animal.farmId);
    } on AuthFailure catch (failure) {
      if (_closed) return;
      final uncertain = sent &&
          (failure.problem == AuthProblem.network ||
              failure.problem == AuthProblem.invalidResponse ||
              failure.status >= 500);
      _set(_state.copyWith(
        registering: false,
        animalError: uncertain
            ? AuthFailure(failure.problem, status: failure.status, code: 'UNCERTAIN')
            : failure,
      ));
      if (failure.code == 'INVENTORY_LIMIT_REACHED') await refreshFoundation();
    }
  }

  void beginMutation() {
    if (!_state.mutation.busy) _set(_state.copyWith(mutation: const AnimalMutation()));
  }

  void consumeMutation() => _set(_state.copyWith(mutation: const AnimalMutation()));

  Future<void> reloadMutation(String id) async {
    if (_state.mutation.busy) return;
    _set(_state.copyWith(mutation: const AnimalMutation()));
    await readAnimal(id);
  }

  Future<void> updateAnimal(AnimalDetail base, AnimalEdit input) async {
    if (_closed ||
        _state.mutation.busy ||
        const {'UNCERTAIN', 'ANIMAL_VERSION_CONFLICT'}.contains(_state.mutation.error?.code)) {
      return;
    }
    final errors = animalEditErrors(base, input);
    if (errors.isNotEmpty) {
      _set(_state.copyWith(
        mutation: AnimalMutation(
          error: AuthFailure(
            AuthProblem.server,
            status: 400,
            code: 'VALIDATION_ERROR',
            fields: errors.map((field) => MapEntry(field, 'invalid')).toList(),
          ),
        ),
      ));
      return;
    }
    await _mutate(base, 'EDIT', () => _repository.updateAnimal(base.id, input));
  }

  Future<void> deactivateAnimal(AnimalDetail base) async {
    if (_closed ||
        _state.mutation.busy ||
        const {'UNCERTAIN', 'ANIMAL_VERSION_CONFLICT'}.contains(_state.mutation.error?.code)) {
      return;
    }
    await _mutate(base, 'DEACTIVATE', () async {
      final latest = await _repository.animal(base.id);
      if (latest.version != base.version || latest.status != base.status) {
        throw AuthFailure(AuthProblem.server, status: 409, code: 'ANIMAL_VERSION_CONFLICT');
      }
      return _repository.deactivateAnimal(base.id);
    });
  }

  Future<void> _mutate(AnimalDetail base, String kind, Future<Object?> Function() operation) async {
    _animalSequence++;
    _set(_state.copyWith(mutation: const AnimalMutation(busy: true)));
    try {
      await operation();
      if (_closed) return;
      _set(_state.copyWith(mutation: AnimalMutation(completed: kind)));
      await readAnimal(base.id);
      await refreshFoundation(reloadAfterCurrent: true);
      await filter(_state.filter, reloadAfterCurrent: true);
    } on AuthFailure catch (failure) {
      if (_closed) return;
      final uncertain = failure.problem == AuthProblem.network ||
          failure.problem == AuthProblem.invalidResponse ||
          failure.status >= 500;
      _set(_state.copyWith(
        mutation: AnimalMutation(
          error: uncertain
              ? AuthFailure(failure.problem, status: failure.status, code: 'UNCERTAIN')
              : failure,
        ),
      ));
      if (failure.status == 403 || failure.status == 404) {
        _set(_state.copyWith(animalDetail: const ReadState(failed: true), animalDetailError: failure));
      }
    }
  }

  Future<void> readAnimal(String id) async {
    if (_closed) return;
    final ticket = ++_animalSequence;
    _set(_state.copyWith(
      animalDetail: const ReadState(loading: true),
      clearDetailError: true,
      animalDetailId: id,
    ));
    try {
      final value = await _repository.animal(id);
      if (!_closed && ticket == _animalSequence) _set(_state.copyWith(animalDetail: ReadState(value: value)));
    } on AuthFailure catch (failure) {
      if (!_closed && ticket == _animalSequence) {
        _set(_state.copyWith(animalDetail: const ReadState(failed: true), animalDetailError: failure));
      }
    }
  }

  void clearCreation() => _set(_state.copyWith(clearCreatedFarm: true, clearSaveError: true));

  @override
  void dispose() {
    observations.dispose();
    _closed = true;
    _sequence++;
    _animalSequence++;
    _state = const LivestockState();
    super.dispose();
  }
}

class ObservationState {
  const ObservationState({
    this.animalId,
    this.items = const ReadState(),
    this.busy = false,
    this.errors = const {},
    this.confirmedFor,
  });

  final String? animalId;
  final ReadState<List<AnimalObservation>> items;
  final bool busy;
  final Map<String, AuthFailure> errors;
  final String? confirmedFor;
}

class AnimalObservationViewModel extends ChangeNotifier {
  AnimalObservationViewModel(this._repository);

  final LivestockRepository _repository;
  ObservationState _state = const ObservationState();
  ObservationState get uiState => _state;
  bool _closed = false;
  int _ticket = 0;

  void _set(ObservationState value) {
    if (_closed) return;
    _state = value;
    notifyListeners();
  }

  Future<void> load(String id) async {
    if (_closed) return;
    final current = ++_ticket;
    _set(ObservationState(
      animalId: id,
      items: const ReadState(loading: true),
      errors: _state.errors,
      confirmedFor: _state.confirmedFor,
    ));
    try {
      final value = await _repository.observations(id);
      if (!_closed && current == _ticket) {
        _set(ObservationState(
          animalId: id,
          items: ReadState(value: value),
          errors: _state.errors,
          confirmedFor: _state.confirmedFor,
        ));
      }
    } on AuthFailure {
      if (!_closed && current == _ticket) {
        _set(ObservationState(
          animalId: id,
          items: const ReadState(failed: true),
          errors: _state.errors,
          confirmedFor: _state.confirmedFor,
        ));
      }
    }
  }

  void begin() => _set(ObservationState(
        animalId: _state.animalId,
        items: _state.items,
        errors: _state.errors,
      ));

  void acknowledge(String id) {
    if (_closed || _state.busy || _state.animalId != id || _state.items.value == null || _state.items.failed) {
      return;
    }
    _set(ObservationState(
      animalId: _state.animalId,
      items: _state.items,
      errors: Map.of(_state.errors)..remove(id),
      confirmedFor: _state.confirmedFor,
    ));
  }

  Future<void> save(String id, String text) async {
    if (_closed || _state.busy || _state.errors[id]?.code == 'UNCERTAIN') return;
    if (!validObservationText(text)) {
      _set(ObservationState(
        animalId: _state.animalId,
        items: _state.items,
        errors: {..._state.errors, id: AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR')},
      ));
      return;
    }
    final errors = Map.of(_state.errors)..remove(id);
    _set(ObservationState(animalId: _state.animalId, items: _state.items, busy: true, errors: errors));
    try {
      await _repository.addObservation(id, text);
      if (_closed) return;
      _set(ObservationState(
        animalId: _state.animalId,
        items: _state.items,
        errors: _state.errors,
        confirmedFor: id,
      ));
      if (_state.animalId == null || _state.animalId == id) await load(id);
    } on AuthFailure catch (failure) {
      if (_closed) return;
      final uncertain = failure.problem == AuthProblem.network ||
          failure.problem == AuthProblem.invalidResponse ||
          failure.status >= 500;
      final actual = uncertain
          ? AuthFailure(failure.problem, status: failure.status, code: 'UNCERTAIN')
          : failure;
      _set(ObservationState(
        animalId: _state.animalId,
        items: actual.code == 'UNCERTAIN' ? const ReadState() : _state.items,
        errors: {..._state.errors, id: actual},
      ));
    }
  }

  @override
  void dispose() {
    _closed = true;
    _ticket++;
    _state = const ObservationState();
    super.dispose();
  }
}
