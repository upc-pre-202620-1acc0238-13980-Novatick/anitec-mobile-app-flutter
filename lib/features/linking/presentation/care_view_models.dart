import 'package:flutter/foundation.dart';

import '../../auth/domain/auth_repository.dart';
import '../../livestock/domain/livestock_repository.dart';
import '../domain/linking_repository.dart';
import 'linking_view_model.dart';

class CareFormState {
  const CareFormState({
    this.farmerId,
    this.animalId,
    this.visitId,
    this.editing,
    this.title = '',
    this.description = '',
    this.date = '',
    this.treatments = const [],
    this.vaccinations = const [],
    this.careItems = const [],
    this.attempted = false,
    this.busy = false,
    this.uncertain = false,
    this.error,
    this.confirmed,
    this.checked = false,
  });

  final String? farmerId;
  final String? animalId;
  final String? visitId;
  final BasicCare? editing;
  final String title;
  final String description;
  final String date;
  final List<CareTreatment> treatments;
  final List<CareVaccination> vaccinations;
  final List<String> careItems;
  final bool attempted;
  final bool busy;
  final bool uncertain;
  final AuthFailure? error;
  final BasicCare? confirmed;
  final bool checked;

  bool get editingCare => editing != null;

  ClinicalDraft get draft =>
      ClinicalDraft(treatments: treatments, vaccinations: vaccinations, careItems: careItems);

  CareFormState copyWith({
    String? farmerId,
    String? animalId,
    String? visitId,
    BasicCare? editing,
    String? title,
    String? description,
    String? date,
    List<CareTreatment>? treatments,
    List<CareVaccination>? vaccinations,
    List<String>? careItems,
    bool? attempted,
    bool? busy,
    bool? uncertain,
    AuthFailure? error,
    BasicCare? confirmed,
    bool? checked,
    bool clearError = false,
    bool clearConfirmed = false,
  }) =>
      CareFormState(
        farmerId: farmerId ?? this.farmerId,
        animalId: animalId ?? this.animalId,
        visitId: visitId ?? this.visitId,
        editing: editing ?? this.editing,
        title: title ?? this.title,
        description: description ?? this.description,
        date: date ?? this.date,
        treatments: treatments ?? this.treatments,
        vaccinations: vaccinations ?? this.vaccinations,
        careItems: careItems ?? this.careItems,
        attempted: attempted ?? this.attempted,
        busy: busy ?? this.busy,
        uncertain: uncertain ?? this.uncertain,
        error: clearError ? null : (error ?? this.error),
        confirmed: clearConfirmed ? null : (confirmed ?? this.confirmed),
        checked: checked ?? this.checked,
      );
}

class BasicCareState {
  const BasicCareState({
    this.history = const LinkRead(),
    this.historyAnimalId,
    this.detail = const LinkRead(),
    this.detailCareId,
    this.items = const LinkRead(),
    this.itemsCareId,
    this.form,
    this.revision = 0,
  });

  final LinkRead<List<CareSummary>> history;
  final String? historyAnimalId;
  final LinkRead<BasicCare> detail;
  final String? detailCareId;
  final LinkRead<List<CareItem>> items;
  final String? itemsCareId;
  final CareFormState? form;
  final int revision;

  BasicCareState copyWith({
    LinkRead<List<CareSummary>>? history,
    String? historyAnimalId,
    LinkRead<BasicCare>? detail,
    String? detailCareId,
    LinkRead<List<CareItem>>? items,
    String? itemsCareId,
    CareFormState? form,
    int? revision,
  }) =>
      BasicCareState(
        history: history ?? this.history,
        historyAnimalId: historyAnimalId ?? this.historyAnimalId,
        detail: detail ?? this.detail,
        detailCareId: detailCareId ?? this.detailCareId,
        items: items ?? this.items,
        itemsCareId: itemsCareId ?? this.itemsCareId,
        form: form ?? this.form,
        revision: revision ?? this.revision,
      );
}

class BasicCareViewModel extends ChangeNotifier {
  BasicCareViewModel(this._repo, this._role, {String Function()? today})
      : _today = today ?? (() => clinicalDateLimit());

  final LinkingRepository _repo;
  final Role _role;
  final String Function() _today;

  BasicCareState _state = const BasicCareState();
  BasicCareState get state => _state;
  bool _closed = false;
  int _historyTicket = 0;
  int _detailTicket = 0;
  int _itemsTicket = 0;
  int _formTicket = 0;
  int _writes = 0;

  bool get writing => _writes > 0;

  Future<T> trackWrite<T>(Future<T> Function() write) async {
    _writes++;
    if (!_closed) notifyListeners();
    try {
      return await write();
    } finally {
      _writes--;
      if (!_closed) notifyListeners();
    }
  }

  void _set(BasicCareState value) {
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

  Future<void> loadHistory(String animalId) async {
    if (_closed) return;
    final ticket = ++_historyTicket;
    _set(_state.copyWith(history: const LinkRead(loading: true), historyAnimalId: animalId));
    final result = await _read(() => _repo.medicalHistory(animalId));
    if (ticket == _historyTicket && _state.historyAnimalId == animalId) {
      _set(_state.copyWith(history: result));
    }
  }

  Future<void> openCare(String careId, String animalId) async {
    if (_closed) return;
    final ticket = ++_detailTicket;
    _set(_state.copyWith(detail: const LinkRead(loading: true), detailCareId: careId));
    final result = await _read(() => _repo.care(careId, animalId));
    if (ticket != _detailTicket || _state.detailCareId != careId) return;
    _set(_state.copyWith(detail: result));
    if (result.value != null) await loadItems(careId);
  }

  Future<void> loadItems(String careId) async {
    if (_closed) return;
    final ticket = ++_itemsTicket;
    _set(_state.copyWith(items: const LinkRead(loading: true), itemsCareId: careId));
    final result = await _read(() => _repo.careItems(careId));
    if (ticket == _itemsTicket && _state.itemsCareId == careId) {
      _set(_state.copyWith(items: result));
    }
  }

  bool get canWrite => _role == Role.VETERINARIO && _repo.clinicalWritesEnabled;

  bool get canAddItems => canWrite;

  void beginCreate({required String farmerId, required String animalId, String? visitId, String date = ''}) {
    if (_closed || !canWrite) return;
    _formTicket++;
    _set(_state.copyWith(
      form: CareFormState(
        farmerId: farmerId,
        animalId: animalId,
        visitId: visitId,
        date: date.isEmpty ? _today() : date,
      ),
    ));
  }

  void beginEdit(BasicCare care, {required String farmerId}) {
    if (_closed || !canWrite || care.version == null) return;
    _formTicket++;
    _set(_state.copyWith(
      form: CareFormState(
        farmerId: farmerId,
        animalId: care.animalId,
        editing: care,
        title: care.title,
        description: care.description,
        date: care.date,
      ),
    ));
  }

  void _edit(CareFormState Function(CareFormState) change) {
    final form = _state.form;
    if (_closed || form == null || form.busy || form.uncertain || form.confirmed != null) return;
    _set(_state.copyWith(form: change(form).copyWith(clearError: true)));
  }

  void title(String value) => _edit((form) => form.copyWith(title: value));

  void description(String value) => _edit((form) => form.copyWith(description: value));

  void date(String value) => _edit((form) => form.copyWith(date: value));

  void addTreatment(CareTreatment treatment) =>
      _edit((form) => form.copyWith(treatments: [...form.treatments, treatment]));

  void removeTreatment(int index) =>
      _edit((form) => form.copyWith(treatments: [...form.treatments]..removeAt(index)));

  void addVaccination(CareVaccination vaccination) =>
      _edit((form) => form.copyWith(vaccinations: [...form.vaccinations, vaccination]));

  void removeVaccination(int index) =>
      _edit((form) => form.copyWith(vaccinations: [...form.vaccinations]..removeAt(index)));

  void addCareItem(String content) {
    if (content.trim().isEmpty) return;
    _edit((form) => form.copyWith(careItems: [...form.careItems, content]));
  }

  void removeCareItem(int index) =>
      _edit((form) => form.copyWith(careItems: [...form.careItems]..removeAt(index)));

  bool valid(CareFormState form) {
    if (form.editingCare) {
      return careInputValid(NewBasicCare(
        animalId: form.animalId ?? '',
        title: form.title,
        description: form.description,
        date: form.date,
      ));
    }
    return careInputValid(
          NewBasicCare(
            animalId: form.animalId ?? '',
            title: form.title,
            description: form.description,
            date: form.date,
          ),
          today: _today(),
        ) &&
        draftValid(form.draft, today: _today());
  }

  Future<void> save() async {
    final form = _state.form;
    if (_closed || form == null || form.busy || form.uncertain || form.confirmed != null) return;
    _set(_state.copyWith(form: form.copyWith(attempted: true)));
    if (!valid(form)) return;
    final ticket = _formTicket;
    _set(_state.copyWith(form: form.copyWith(busy: true, clearError: true)));
    try {
      final BasicCare saved;
      if (form.editingCare) {
        saved = await _repo.editCare(
          form.editing!,
          NewBasicCare(
            animalId: form.animalId!,
            title: form.title,
            description: form.description,
            date: form.date,
          ),
        );
      } else {
        saved = await _repo.createCare(
          form.farmerId!,
          NewBasicCare(
            animalId: form.animalId!,
            title: form.title,
            description: form.description,
            date: form.date,
            draft: form.draft,
            visitId: form.visitId,
          ),
        );
      }
      if (ticket != _formTicket) return;
      _set(_state.copyWith(
        form: _state.form!.copyWith(busy: false, confirmed: saved),
        revision: _state.revision + 1,
        detail: LinkRead(value: saved),
        detailCareId: saved.id,
      ));
      await loadHistory(saved.animalId);
    } catch (error) {
      final failure = error is AuthFailure ? error : AuthFailure(AuthProblem.invalidResponse);
      if (ticket == _formTicket) {
        _set(_state.copyWith(
          form: _state.form!.copyWith(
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
    if (_closed || form == null || !form.uncertain || form.busy || form.animalId == null) return;
    final ticket = _formTicket;
    _set(_state.copyWith(form: form.copyWith(busy: true, checked: false)));
    final history = await _read(() => _repo.medicalHistory(form.animalId!));
    if (ticket != _formTicket) return;
    _set(_state.copyWith(
      form: _state.form!.copyWith(busy: false, checked: history.error == null),
      history: history,
      historyAnimalId: form.animalId,
    ));
  }

  void acknowledgeUncertain() {
    final form = _state.form;
    if (form == null || form.busy || !form.checked) return;
    _set(_state.copyWith(form: form.copyWith(uncertain: false, clearError: true, checked: false)));
  }

  bool closeForm() {
    final form = _state.form;
    if (form == null) return true;
    if (form.busy || form.uncertain) return false;
    _formTicket++;
    _set(_state.copyWith(form: null));
    return true;
  }

  Future<void> addItem(String careId, String animalId, String content) async {
    if (_closed || !canAddItems || !careItemValid(content)) return;
    try {
      await trackWrite(() => _repo.addCareItem(careId, animalId, content));
    } catch (_) {
      // The refresh below reflects whatever the server actually stored.
    }
    if (!_closed) await loadItems(careId);
  }

  @override
  void dispose() {
    _closed = true;
    _historyTicket++;
    _detailTicket++;
    _itemsTicket++;
    _formTicket++;
    _state = const BasicCareState();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Recent care feed
// ---------------------------------------------------------------------------

class RecentCareState {
  const RecentCareState({
    this.entries = const [],
    this.page = 0,
    this.hasNext = false,
    this.loading = false,
    this.error,
    this.enabled = true,
  });

  final List<RecentCare> entries;
  final int page;
  final bool hasNext;
  final bool loading;
  final AuthFailure? error;
  final bool enabled;
}

class RecentCareViewModel extends ChangeNotifier {
  RecentCareViewModel(this._repo);

  final LinkingRepository _repo;
  static const int pageSize = 10;

  RecentCareState _state = const RecentCareState();
  RecentCareState get state => _state;
  bool _closed = false;
  int _ticket = 0;
  Future<void>? _refreshing;
  bool _refreshQueued = false;

  void _set(RecentCareState value) {
    if (_closed) return;
    _state = value;
    notifyListeners();
  }

  Future<void> load({bool reloadAfterCurrent = false}) {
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
          if (!_closed) await _loadFirst();
        } while (_refreshQueued && !_closed);
      } finally {
        _refreshing = null;
      }
    });
  }

  Future<void> _loadFirst() async {
    if (_closed) return;
    if (!_repo.recentCareEnabled) {
      _set(const RecentCareState(enabled: false));
      return;
    }
    final ticket = ++_ticket;
    final previous = _state;
    _set(RecentCareState(entries: _state.entries, hasNext: _state.hasNext, loading: true));
    try {
      final result = await _repo.recentCare(0, pageSize);
      if (ticket != _ticket) return;
      _set(RecentCareState(
        entries: _dedupe(result.entries),
        page: 0,
        hasNext: result.hasNext,
        enabled: true,
      ));
    } on AuthFailure catch (failure) {
      if (ticket == _ticket) {
        final temporary = failure.problem == AuthProblem.network || failure.status >= 500;
        _set(RecentCareState(
          entries: temporary ? previous.entries : const [],
          page: temporary ? previous.page : 0,
          hasNext: temporary && previous.hasNext,
          error: failure,
        ));
      }
    } catch (_) {
      if (ticket == _ticket) {
        _set(RecentCareState(error: AuthFailure(AuthProblem.invalidResponse), enabled: true));
      }
    }
  }

  Future<void> loadMore() async {
    if (_closed || _state.loading || !_state.hasNext) return;
    final ticket = _ticket;
    final page = _state.page + 1;
    _set(RecentCareState(
      entries: _state.entries,
      page: _state.page,
      hasNext: _state.hasNext,
      loading: true,
      enabled: true,
    ));
    try {
      final result = await _repo.recentCare(page, pageSize);
      if (ticket != _ticket) return;
      _set(RecentCareState(
        entries: _dedupe([..._state.entries, ...result.entries]),
        page: page,
        hasNext: result.hasNext,
        enabled: true,
      ));
    } on AuthFailure catch (failure) {
      if (ticket == _ticket) {
        _set(RecentCareState(
          entries: _state.entries,
          page: _state.page,
          hasNext: _state.hasNext,
          error: failure,
          enabled: true,
        ));
      }
    } catch (_) {
      if (ticket == _ticket) {
        _set(RecentCareState(
          entries: _state.entries,
          page: _state.page,
          hasNext: _state.hasNext,
          error: AuthFailure(AuthProblem.invalidResponse),
          enabled: true,
        ));
      }
    }
  }

  List<RecentCare> _dedupe(List<RecentCare> entries) {
    final seen = <String>{};
    return entries.where((entry) => seen.add(entry.summary.id)).toList();
  }

  @override
  void dispose() {
    _closed = true;
    _ticket++;
    _state = const RecentCareState();
    super.dispose();
  }
}
