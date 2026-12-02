import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../../auth/domain/auth_repository.dart';
import '../../livestock/domain/livestock_repository.dart' show AnimalDetail, AnimalObservation, AnimalSummary, Farm, Inventory;
import '../domain/linking_repository.dart';

bool _temporary(AuthFailure failure) =>
    failure.problem == AuthProblem.network || failure.status >= 500;

class LinkRead<T> {
  const LinkRead({this.value, this.loading = false, this.error});

  final T? value;
  final bool loading;
  final AuthFailure? error;

  bool get failed => error != null;
}

class LinkingState {
  const LinkingState({
    this.links = const LinkRead(),
    this.pending = const LinkRead(),
    this.farmers = const LinkRead(),
    this.capacity = const LinkRead(),
    this.busy = false,
    this.error,
    this.notice,
    this.uncertain = false,
    this.sent,
    this.farmerContext,
    this.farms = const LinkRead(),
    this.animals = const LinkRead(),
    this.animal = const LinkRead(),
    this.animalId,
    this.observations = const LinkRead(),
    this.observationAnimalId,
    this.today = const LinkRead(),
    this.visitDay,
  });

  final LinkRead<List<VetLink>> links;
  final LinkRead<List<PendingInvitation>> pending;
  final LinkRead<List<LinkedFarmer>> farmers;
  final LinkRead<LinkCapacity> capacity;
  final bool busy;
  final AuthFailure? error;
  final String? notice;
  final bool uncertain;
  final Invitation? sent;
  final String? farmerContext;
  final LinkRead<List<Farm>> farms;
  final LinkRead<Inventory> animals;
  final LinkRead<AnimalDetail> animal;
  final String? animalId;
  final LinkRead<List<AnimalObservation>> observations;
  final String? observationAnimalId;
  final LinkRead<List<HomeVisit>> today;
  final VisitDay? visitDay;

  LinkingState copyWith({
    LinkRead<List<VetLink>>? links,
    LinkRead<List<PendingInvitation>>? pending,
    LinkRead<List<LinkedFarmer>>? farmers,
    LinkRead<LinkCapacity>? capacity,
    bool? busy,
    AuthFailure? error,
    String? notice,
    bool? uncertain,
    Invitation? sent,
    String? farmerContext,
    LinkRead<List<Farm>>? farms,
    LinkRead<Inventory>? animals,
    LinkRead<AnimalDetail>? animal,
    String? animalId,
    LinkRead<List<AnimalObservation>>? observations,
    String? observationAnimalId,
    LinkRead<List<HomeVisit>>? today,
    VisitDay? visitDay,
    bool clearError = false,
    bool clearNotice = false,
    bool clearSent = false,
  }) =>
      LinkingState(
        links: links ?? this.links,
        pending: pending ?? this.pending,
        farmers: farmers ?? this.farmers,
        capacity: capacity ?? this.capacity,
        busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
        notice: clearNotice ? null : (notice ?? this.notice),
        uncertain: uncertain ?? this.uncertain,
        sent: clearSent ? null : (sent ?? this.sent),
        farmerContext: farmerContext ?? this.farmerContext,
        farms: farms ?? this.farms,
        animals: animals ?? this.animals,
        animal: animal ?? this.animal,
        animalId: animalId ?? this.animalId,
        observations: observations ?? this.observations,
        observationAnimalId: observationAnimalId ?? this.observationAnimalId,
        today: today ?? this.today,
        visitDay: visitDay ?? this.visitDay,
      );
}

class LinkingViewModel extends ChangeNotifier {
  LinkingViewModel(this._repo, this.role);

  final LinkingRepository _repo;
  final Role role;

  LinkingState _state = const LinkingState();
  LinkingState get state => _state;
  bool _closed = false;
  int _generation = 0;
  Future<void>? _refreshing;
  bool _refreshQueued = false;
  int _todayTicket = 0;
  int _farmTicket = 0;
  int _animalListTicket = 0;
  int _animalTicket = 0;
  int _observationTicket = 0;

  void _set(LinkingState value) {
    if (_closed) return;
    _state = value;
    notifyListeners();
  }

  Future<T> _read<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw AuthFailure(AuthProblem.invalidResponse);
    }
  }

  Future<void> readToday([VisitDay? day]) async {
    if (role != Role.VETERINARIO || _closed) return;
    final target = day ?? VisitDay.current();
    final sameDay = _state.visitDay?.start == target.start && _state.visitDay?.end == target.end;
    if (sameDay && _state.today.loading) return;
    final ticket = ++_todayTicket;
    _set(_state.copyWith(today: const LinkRead(loading: true), visitDay: target));
    try {
      final value = await _repo.todayVisits(target);
      if (ticket == _todayTicket) _set(_state.copyWith(today: LinkRead(value: value)));
    } on AuthFailure catch (failure) {
      if (ticket == _todayTicket) _set(_state.copyWith(today: LinkRead(error: failure)));
    }
  }

  Future<void> refresh({bool reloadAfterCurrent = false}) {
    if (_closed) return Future.value();
    final current = _refreshing;
    if (current != null) {
      _refreshQueued |= reloadAfterCurrent;
      return current;
    }
    return _refreshing = Future<void>.microtask(() async {
      try {
        do {
          _refreshQueued = false;
          if (!_closed) await _refreshOverview();
        } while (_refreshQueued && !_closed);
      } finally {
        _refreshing = null;
      }
    });
  }

  Future<void> _refreshOverview() async {
    final generation = ++_generation;
    final vet = role == Role.VETERINARIO;
    final previous = _state;
    _set(_state.copyWith(
      links: LinkRead(value: previous.links.value, loading: true),
      pending: LinkRead(value: previous.pending.value, loading: vet),
      farmers: LinkRead(value: previous.farmers.value, loading: vet),
      capacity: LinkRead(value: previous.capacity.value, loading: vet),
    ));

    Future<void> load<T>(Future<T> Function() call, T? stale, LinkingState Function(LinkRead<T>) apply) async {
      if (_closed || generation != _generation) return;
      LinkRead<T> result;
      try {
        result = LinkRead(value: await _read(call));
      } on AuthFailure catch (failure) {
        result = LinkRead<T>(value: _temporary(failure) ? stale : null, error: failure);
      }
      if (generation == _generation) _set(apply(result));
    }

    await load(_repo.links, previous.links.value, (value) => _state.copyWith(links: value));
    if (vet) {
      await load(_repo.pending, previous.pending.value, (value) => _state.copyWith(pending: value));
      await load(_repo.farmers, previous.farmers.value, (value) => _state.copyWith(farmers: value));
      await load(_repo.capacity, previous.capacity.value, (value) => _state.copyWith(capacity: value));
    }
  }
  void _context(String id) {
    if (_state.farmerContext == id) return;
    _farmTicket++;
    _animalListTicket++;
    _animalTicket++;
    _observationTicket++;
    _set(_state.copyWith(
      farmerContext: id,
      farms: const LinkRead(),
      animals: const LinkRead(),
      animal: const LinkRead(),
      observations: const LinkRead(),
    ));
  }

  Future<void> readFarms(String id) async {
    if (role != Role.VETERINARIO || _closed) return;
    _context(id);
    final ticket = ++_farmTicket;
    _set(_state.copyWith(farms: const LinkRead(loading: true)));
    try {
      final value = await _read(() => _repo.farms(id));
      if (ticket == _farmTicket && _state.farmerContext == id) {
        _set(_state.copyWith(farms: LinkRead(value: value)));
      }
    } on AuthFailure catch (failure) {
      if (ticket == _farmTicket && _state.farmerContext == id) {
        _set(_state.copyWith(farms: LinkRead(error: failure)));
      }
    }
  }

  Future<void> readAnimals(String id) async {
    if (role != Role.VETERINARIO || _closed) return;
    _context(id);
    final ticket = ++_animalListTicket;
    _set(_state.copyWith(animals: const LinkRead(loading: true), animal: const LinkRead()));
    try {
      final value = await _read(() => _repo.animals(id));
      if (ticket == _animalListTicket && _state.farmerContext == id) {
        _set(_state.copyWith(animals: LinkRead(value: value)));
      }
    } on AuthFailure catch (failure) {
      if (ticket == _animalListTicket && _state.farmerContext == id) {
        _set(_state.copyWith(animals: LinkRead(error: failure)));
      }
    }
  }

  Future<void> readAnimal(String farmer, String id) async {
    if (role != Role.VETERINARIO || _closed) return;
    _context(farmer);
    final ticket = ++_animalTicket;
    _set(_state.copyWith(animal: const LinkRead(loading: true), animalId: id));
    try {
      final value = await _read(() => _repo.animal(farmer, id));
      if (ticket == _animalTicket && _state.farmerContext == farmer && _state.animalId == id) {
        _set(_state.copyWith(animal: LinkRead(value: value)));
      }
    } on AuthFailure catch (failure) {
      if (ticket == _animalTicket && _state.farmerContext == farmer && _state.animalId == id) {
        _set(_state.copyWith(animal: LinkRead(error: failure)));
      }
    }
  }

  Future<void> readObservations(String farmer, String id) async {
    if (role != Role.VETERINARIO || _closed) return;
    _context(farmer);
    final ticket = ++_observationTicket;
    _set(_state.copyWith(observations: const LinkRead(loading: true), observationAnimalId: id));
    try {
      final value = await _read(() => _repo.observations(farmer, id));
      if (ticket == _observationTicket && _state.farmerContext == farmer && _state.observationAnimalId == id) {
        _set(_state.copyWith(observations: LinkRead(value: value)));
      }
    } on AuthFailure catch (failure) {
      if (ticket == _observationTicket && _state.farmerContext == farmer && _state.observationAnimalId == id) {
        _set(_state.copyWith(observations: LinkRead(error: failure)));
      }
    }
  }

  void clearNotice() => _set(_state.copyWith(clearError: true, clearNotice: true));

  void consumeNotice(String expected) {
    if (_state.notice == expected) _set(_state.copyWith(clearNotice: true));
  }

  Future<void> invite(String email, String language) async {
    if (role != Role.GANADERO || !validVetEmail(email) || _state.sent != null) return;
    await _mutate(invite: true, call: () async {
      final sent = await _repo.invite(email, language);
      if (_closed) return;
      _set(_state.copyWith(sent: sent, notice: sent.delivery == 'SENT' ? 'sent' : 'unconfirmed'));
    });
  }

  void acknowledgeUncertain() {
    if (!_state.busy) _set(_state.copyWith(uncertain: false, clearError: true));
  }

  void newInvite() {
    if (!_state.busy) _set(_state.copyWith(clearSent: true, clearError: true, clearNotice: true));
  }

  Future<void> respond(String id, bool accept) async {
    if (role != Role.VETERINARIO) return;
    await _mutate(invite: false, call: () async {
      await _repo.respond(id, accept);
      if (_closed) return;
      _generation++;
      final pending = _state.pending.value;
      _set(_state.copyWith(
        pending: LinkRead(value: pending?.where((item) => item.id != id).toList()),
        notice: accept ? null : 'rejected',
        clearNotice: accept,
      ));
    });
  }

  Future<void> revoke(String id) async {
    if (role != Role.GANADERO) return;
    await _mutate(invite: false, call: () async {
      await _repo.revoke(id);
      if (_closed) return;
      _set(_state.copyWith(notice: 'revoked'));
    });
  }

  Future<void> _mutate({required bool invite, required Future<void> Function() call}) async {
    if (_closed || _state.busy || _state.uncertain) return;
    _set(_state.copyWith(busy: true, clearError: true, clearNotice: true));
    try {
      await call();
      if (!_closed) await refresh(reloadAfterCurrent: true);
    } on AuthFailure catch (failure) {
      if (_closed) return;
      final uncertain = failure.problem == AuthProblem.network ||
          failure.problem == AuthProblem.invalidResponse ||
          failure.status >= 500;
      _set(_state.copyWith(error: failure, uncertain: uncertain));
      if (!invite) await refresh(reloadAfterCurrent: true);
    } catch (_) {
      _set(_state.copyWith(
        error: AuthFailure(AuthProblem.invalidResponse),
        uncertain: true,
      ));
    } finally {
      if (!_closed) _set(_state.copyWith(busy: false));
    }
  }

  @override
  void dispose() {
    _closed = true;
    _generation++;
    _todayTicket++;
    _state = const LinkingState();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Farmer upcoming visits
// ---------------------------------------------------------------------------

class FarmerVisitsState {
  const FarmerVisitsState({this.items, this.loading = false, this.error});

  final List<FarmerVisit>? items;
  final bool loading;
  final AuthFailure? error;
}

class FarmerVisitsViewModel extends ChangeNotifier {
  FarmerVisitsViewModel(this._repo, this._role, {int Function()? now})
      : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final LinkingRepository _repo;
  final Role _role;
  final int Function() _now;

  FarmerVisitsState _state = const FarmerVisitsState();
  FarmerVisitsState get state => _state;
  int _ticket = 0;
  bool _closed = false;

  Future<void> load() async {
    if (_closed || _state.loading) return;
    final request = ++_ticket;
    final previous = _state.items;
    _state = FarmerVisitsState(items: previous, loading: true);
    notifyListeners();
    try {
      if (_role != Role.GANADERO) {
        throw AuthFailure(AuthProblem.forbidden, status: 403);
      }
      final items = (await _repo.upcomingVisits())
          .where((item) => item.visit.status == 'PROGRAMADA' && item.visit.time > _now())
          .toList()
        ..sort((a, b) {
          final byTime = a.visit.time.compareTo(b.visit.time);
          return byTime != 0 ? byTime : a.visit.id.compareTo(b.visit.id);
        });
      if (request == _ticket) {
        _state = FarmerVisitsState(items: items);
        notifyListeners();
      }
    } on AuthFailure catch (failure) {
      if (request == _ticket) {
        _state = FarmerVisitsState(items: _temporary(failure) ? previous : null, error: failure);
        notifyListeners();
      }
    } catch (_) {
      if (request == _ticket) {
        _state = FarmerVisitsState(error: AuthFailure(AuthProblem.invalidResponse));
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    _ticket++;
    _state = const FarmerVisitsState();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Visit agenda, scheduling and rescheduling
// ---------------------------------------------------------------------------

class VisitFormState {
  const VisitFormState({
    this.owner,
    this.animal,
    this.fixed = false,
    this.farmers = const LinkRead(),
    this.animals = const LinkRead(),
    this.reason = '',
    this.date = '',
    this.time = '',
    this.attempted = false,
    this.busy = false,
    this.uncertain = false,
    this.error,
    this.confirmed,
    this.checked = false,
  });

  final String? owner;
  final String? animal;
  final bool fixed;
  final LinkRead<List<LinkedFarmer>> farmers;
  final LinkRead<List<AnimalSummary>> animals;
  final String reason;
  final String date;
  final String time;
  final bool attempted;
  final bool busy;
  final bool uncertain;
  final AuthFailure? error;
  final String? confirmed;
  final bool checked;

  VisitFormState copyWith({
    String? owner,
    String? animal,
    bool? fixed,
    LinkRead<List<LinkedFarmer>>? farmers,
    LinkRead<List<AnimalSummary>>? animals,
    String? reason,
    String? date,
    String? time,
    bool? attempted,
    bool? busy,
    bool? uncertain,
    AuthFailure? error,
    String? confirmed,
    bool? checked,
    bool clearError = false,
    bool clearConfirmed = false,
  }) =>
      VisitFormState(
        owner: owner ?? this.owner,
        animal: animal ?? this.animal,
        fixed: fixed ?? this.fixed,
        farmers: farmers ?? this.farmers,
        animals: animals ?? this.animals,
        reason: reason ?? this.reason,
        date: date ?? this.date,
        time: time ?? this.time,
        attempted: attempted ?? this.attempted,
        busy: busy ?? this.busy,
        uncertain: uncertain ?? this.uncertain,
        error: clearError ? null : (error ?? this.error),
        confirmed: clearConfirmed ? null : (confirmed ?? this.confirmed),
        checked: checked ?? this.checked,
      );
}

class VisitRescheduleState {
  const VisitRescheduleState({
    this.visit,
    this.date = '',
    this.time = '',
    this.busy = false,
    this.uncertain = false,
    this.error,
    this.confirmed,
  });

  final HomeVisit? visit;
  final String date;
  final String time;
  final bool busy;
  final bool uncertain;
  final AuthFailure? error;
  final HomeVisit? confirmed;

  VisitRescheduleState copyWith({
    HomeVisit? visit,
    String? date,
    String? time,
    bool? busy,
    bool? uncertain,
    AuthFailure? error,
    HomeVisit? confirmed,
    bool clearError = false,
    bool clearConfirmed = false,
  }) =>
      VisitRescheduleState(
        visit: visit ?? this.visit,
        date: date ?? this.date,
        time: time ?? this.time,
        busy: busy ?? this.busy,
        uncertain: uncertain ?? this.uncertain,
        error: clearError ? null : (error ?? this.error),
        confirmed: clearConfirmed ? null : (confirmed ?? this.confirmed),
      );
}

class VisitsState {
  const VisitsState({
    this.day,
    this.agenda = const LinkRead(),
    this.detail,
    this.detailLoading = false,
    this.detailError,
    this.detailVerified = false,
    this.form = const VisitFormState(),
    this.revision = 0,
    this.reschedule = const VisitRescheduleState(),
  });

  final VisitDay? day;
  final LinkRead<List<HomeVisit>> agenda;
  final HomeVisit? detail;
  final bool detailLoading;
  final AuthFailure? detailError;
  final bool detailVerified;
  final VisitFormState form;
  final int revision;
  final VisitRescheduleState reschedule;

  VisitsState copyWith({
    VisitDay? day,
    LinkRead<List<HomeVisit>>? agenda,
    HomeVisit? detail,
    bool? detailLoading,
    AuthFailure? detailError,
    bool? detailVerified,
    VisitFormState? form,
    int? revision,
    VisitRescheduleState? reschedule,
    bool clearDetail = false,
    bool clearDetailError = false,
  }) =>
      VisitsState(
        day: day ?? this.day,
        agenda: agenda ?? this.agenda,
        detail: clearDetail ? null : (detail ?? this.detail),
        detailLoading: detailLoading ?? this.detailLoading,
        detailError: clearDetailError ? null : (detailError ?? this.detailError),
        detailVerified: detailVerified ?? this.detailVerified,
        form: form ?? this.form,
        revision: revision ?? this.revision,
        reschedule: reschedule ?? this.reschedule,
      );
}

class VisitsViewModel extends ChangeNotifier {
  VisitsViewModel(this._repo, this._role, {int Function()? now})
      : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  final LinkingRepository _repo;
  final Role _role;
  final int Function() _now;

  VisitsState _state = const VisitsState();
  VisitsState get state => _state;
  bool _closed = false;
  int _agendaTicket = 0;
  int _formTicket = 0;
  int _animalTicket = 0;
  int _detailTicket = 0;

  bool get _allowed => !_closed && _role == Role.VETERINARIO;

  void _set(VisitsState value) {
    if (_closed) return;
    _state = value;
    notifyListeners();
  }

  Future<LinkRead<T>> _read<T>(Future<T> Function() call) async {
    try {
      return LinkRead(value: await call());
    } on AuthFailure catch (failure) {
      return LinkRead<T>(error: failure);
    } catch (_) {
      return LinkRead<T>(error: AuthFailure(AuthProblem.invalidResponse));
    }
  }

  void focusDay(VisitDay day) {
    if (!_allowed) return;
    _agendaTicket++;
    _set(_state.copyWith(day: day, agenda: const LinkRead()));
  }

  Future<void> load([VisitDay? day]) async {
    if (!_allowed) return;
    final target = day ?? _state.day ?? VisitDay.current();
    final sameDay = _state.day?.start == target.start && _state.day?.end == target.end;
    if (sameDay && _state.agenda.loading) return;
    final ticket = ++_agendaTicket;
    final previous = sameDay ? _state.agenda.value : null;
    _set(_state.copyWith(day: target, agenda: LinkRead(value: previous, loading: true)));
    final result = await _read(() => _repo.todayVisits(target));
    if (ticket == _agendaTicket) {
      final failure = result.error;
      _set(_state.copyWith(agenda: failure != null && _temporary(failure)
          ? LinkRead(value: previous, error: failure)
          : result));
    }
  }

  void select(HomeVisit visit) {
    if (!_allowed) return;
    _detailTicket++;
    _set(_state.copyWith(detail: visit, detailLoading: false, clearDetailError: true, detailVerified: false));
  }

  Future<void> loadDetail(String id, VisitDay day) async {
    if (!_allowed) return;
    final ticket = ++_detailTicket;
    _set(_state.copyWith(clearDetail: true, detailLoading: true, clearDetailError: true, detailVerified: false));
    final result = await _read(() => _repo.todayVisits(day));
    if (ticket != _detailTicket) return;
    final item = result.value?.where((visit) => visit.id == id).firstOrNull;
    _set(_state.copyWith(
      detail: item,
      detailLoading: false,
      detailError: result.error ??
          (result.value != null && item == null ? AuthFailure(AuthProblem.server, status: 404) : null),
      detailVerified: item != null,
    ));
  }

  Future<void> careRecorded(HomeVisit visit) async {
    if (!_allowed) return;
    _set(_state.copyWith(revision: _state.revision + 1));
    await load(_state.day ?? VisitDay.current());
    await loadDetail(visit.id, VisitDay.current(now: visit.time));
  }

  bool canReschedule({int? instant}) {
    final now = instant ?? _now();
    final visit = _state.detail;
    return _allowed &&
        _state.detailVerified &&
        visit != null &&
        displayStatus(visit, now) == VisitDisplayStatus.overdue &&
        hasCareRegistrationContext(visit);
  }

  void beginReschedule() {
    if (!canReschedule() || _state.reschedule.visit != null) return;
    _set(_state.copyWith(
      reschedule: VisitRescheduleState(visit: _state.detail, date: '', time: ''),
    ));
  }

  void rescheduleDate(String value) {
    if (!_allowed || _state.reschedule.busy || _state.reschedule.uncertain) return;
    _set(_state.copyWith(reschedule: _state.reschedule.copyWith(date: value, clearError: true)));
  }

  void rescheduleTime(String value) {
    if (!_allowed || _state.reschedule.busy || _state.reschedule.uncertain) return;
    _set(_state.copyWith(reschedule: _state.reschedule.copyWith(time: value, clearError: true)));
  }

  bool closeReschedule() {
    if (_state.reschedule.busy || _state.reschedule.uncertain) return false;
    _set(_state.copyWith(reschedule: const VisitRescheduleState()));
    return true;
  }

  Future<void> saveReschedule() async {
    final form = _state.reschedule;
    final visit = form.visit;
    if (visit == null ||
        form.busy ||
        form.uncertain ||
        form.confirmed != null ||
        !canReschedule() ||
        _state.detail?.id != visit.id ||
        _state.detail?.time != visit.time) {
      return;
    }
    final scheduled = visitLocalMillis(form.date, form.time);
    if (scheduled == null || scheduled <= _now()) {
      _set(_state.copyWith(
        reschedule: form.copyWith(error: AuthFailure(AuthProblem.server, status: 400, code: 'INVALID_DATE')),
      ));
      return;
    }
    _set(_state.copyWith(reschedule: form.copyWith(busy: true, clearError: true)));
    final result = await _read(() => _repo.rescheduleVisit(visit, scheduled));
    final confirmed = result.value;
    if (confirmed != null) {
      _confirmReschedule(confirmed);
      return;
    }
    final error = result.error ?? AuthFailure(AuthProblem.invalidResponse);
    final uncertain = error.problem == AuthProblem.network ||
        error.problem == AuthProblem.invalidResponse ||
        error.status >= 500;
    _set(_state.copyWith(reschedule: form.copyWith(busy: false, uncertain: uncertain, error: error)));
    if (const {403, 404, 409}.contains(error.status)) {
      await load();
      await loadDetail(visit.id, VisitDay.current(now: visit.time));
    }
  }

  Future<void> checkReschedule() async {
    final form = _state.reschedule;
    final visit = form.visit;
    if (!_allowed || visit == null || !form.uncertain || form.busy) return;
    final scheduled = visitLocalMillis(form.date, form.time);
    if (scheduled == null) return;
    _set(_state.copyWith(reschedule: form.copyWith(busy: true, clearError: true)));
    final result = await _read(() => _repo.todayVisits(VisitDay.current(now: scheduled)));
    final confirmed = result.value?.where((item) => item.id == visit.id && item.time == scheduled).firstOrNull;
    if (confirmed != null) {
      _confirmReschedule(confirmed);
      return;
    }
    final error = result.error;
    _set(_state.copyWith(
      reschedule: form.copyWith(
        busy: false,
        uncertain: error != null,
        error: error ?? AuthFailure(AuthProblem.server, status: 409, code: 'INVALID_STATE_TRANSITION'),
      ),
    ));
    if (error == null) {
      await load();
      await loadDetail(visit.id, VisitDay.current(now: visit.time));
    }
  }

  void _confirmReschedule(HomeVisit visit) {
    _detailTicket++;
    _set(_state.copyWith(
      detail: visit,
      detailLoading: false,
      clearDetailError: true,
      detailVerified: true,
      revision: _state.revision + 1,
      reschedule: VisitRescheduleState(confirmed: visit),
    ));
    load(VisitDay.current(now: visit.time));
  }

  Future<void> begin({String? owner, String? animal}) async {
    if (!_allowed || _state.form.busy || _state.form.uncertain) return;
    final ticket = ++_formTicket;
    _animalTicket++;
    _set(_state.copyWith(
      form: VisitFormState(
        owner: owner,
        animal: animal,
        fixed: owner != null && animal != null,
        farmers: const LinkRead(loading: true),
      ),
    ));
    final result = await _read(() => _repo.farmers());
    if (ticket != _formTicket) return;
    _set(_state.copyWith(form: _state.form.copyWith(farmers: result)));
    if (owner != null) await chooseOwner(owner, animal);
  }

  Future<void> chooseOwner(String owner, [String? selectedAnimal]) async {
    if (!_allowed || _state.form.busy || _state.form.uncertain) return;
    final current = _state.form;
    if (current.farmers.value?.any((farmer) => farmer.id == owner) != true) return;
    final formTicket = _formTicket;
    final ticket = ++_animalTicket;
    _set(_state.copyWith(
      form: current.copyWith(
        owner: owner,
        animal: selectedAnimal,
        animals: const LinkRead(loading: true),
        clearError: true,
      ),
    ));
    final result = await _read(() => _repo.animals(owner).then((inventory) => inventory.content));
    if (formTicket != _formTicket || ticket != _animalTicket) return;
    final chosen = current.fixed
        ? selectedAnimal
        : (result.value?.any((item) => item.id == selectedAnimal) == true ? selectedAnimal : null);
    _set(_state.copyWith(form: _state.form.copyWith(animals: result, animal: chosen)));
  }

  void chooseAnimal(String id) {
    final animals = _state.form.animals.value;
    if (animals?.any((item) => item.id == id) != true) return;
    _edit((form) => form.copyWith(animal: id));
  }

  void _edit(VisitFormState Function(VisitFormState) change) {
    if (!_allowed || _state.form.busy || _state.form.uncertain) return;
    _set(_state.copyWith(
      form: change(_state.form).copyWith(clearError: true, clearConfirmed: true),
    ));
  }

  void reason(String value) => _edit((form) => form.copyWith(reason: value));

  void date(String value) => _edit((form) => form.copyWith(date: value));

  void time(String value) => _edit((form) => form.copyWith(time: value));

  bool canSave([VisitFormState? form]) {
    final value = form ?? _state.form;
    return visitInputValid(
          owner: value.owner,
          animal: value.animal,
          reason: value.reason,
          date: value.date,
          time: value.time,
          now: _now(),
        ) &&
        value.animals.value?.any((item) => item.id == value.animal) == true;
  }

  Future<void> save() async {
    if (!_allowed) return;
    final form = _state.form;
    if (form.busy || form.uncertain || form.confirmed != null) return;
    _set(_state.copyWith(form: form.copyWith(attempted: true)));
    if (!canSave(form)) return;
    final ticket = _formTicket;
    final millis = visitLocalMillis(form.date, form.time)!;
    final utc = VisitDay.current(now: millis).utc(millis);
    _set(_state.copyWith(form: form.copyWith(busy: true, clearError: true)));
    try {
      final id = await _repo.scheduleVisit(form.owner!, form.animal!, utc, form.reason);
      if (ticket == _formTicket) {
        _set(_state.copyWith(
          form: _state.form.copyWith(busy: false, confirmed: id),
          revision: _state.revision + 1,
        ));
        await load(VisitDay.current(now: millis));
      }
    } catch (error) {
      final failure = error is AuthFailure ? error : AuthFailure(AuthProblem.invalidResponse);
      if (ticket == _formTicket) {
        _set(_state.copyWith(
          form: _state.form.copyWith(
            busy: false,
            error: failure,
            uncertain: failure.problem == AuthProblem.network ||
                failure.problem == AuthProblem.invalidResponse ||
                failure.status >= 500,
            checked: false,
          ),
        ));
      }
    }
  }

  Future<void> checkUncertain() async {
    final form = _state.form;
    if (!_allowed || !form.uncertain || form.busy) return;
    final millis = visitLocalMillis(form.date, form.time);
    if (millis == null) return;
    _set(_state.copyWith(form: form.copyWith(busy: true, checked: false)));
    final ticket = _formTicket;
    final result = await _read(() => _repo.todayVisits(VisitDay.current(now: millis)));
    if (ticket == _formTicket) {
      _set(_state.copyWith(
        day: VisitDay.current(now: millis),
        agenda: result,
        form: _state.form.copyWith(
          busy: false,
          checked: result.value != null && result.error == null,
        ),
      ));
    }
  }

  void acknowledgeUncertain() {
    if (_allowed && _state.form.checked && !_state.form.busy) {
      _set(_state.copyWith(form: _state.form.copyWith(uncertain: false, clearError: true, checked: false)));
    }
  }

  bool dismiss() {
    if (_state.form.busy || _state.form.uncertain) return false;
    _formTicket++;
    _animalTicket++;
    _set(_state.copyWith(form: const VisitFormState()));
    return true;
  }

  @override
  void dispose() {
    _closed = true;
    _agendaTicket++;
    _formTicket++;
    _detailTicket++;
    _state = const VisitsState();
    super.dispose();
  }
}
