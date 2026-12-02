// ignore_for_file: prefer_initializing_formals
import 'package:collection/collection.dart';

import '../../../core/date_utils.dart';
import '../../../core/network/authorized_requests.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/domain/livestock_repository.dart';
import '../../livestock/infrastructure/livestock_api.dart';
import '../../livestock/infrastructure/livestock_repository_impl.dart';
import '../domain/linking_repository.dart';
import 'linking_api.dart';

class LinkingRepositoryImpl implements LinkingRepository {
  LinkingRepositoryImpl(
    this._api,
    this._requests,
    this._livestock, {
    this.clinicalWritesEnabled = true,
    required Profile? Function() profile,
  }) : _profile = profile;

  final LinkingApi _api;
  final AuthorizedRequests _requests;
  final LivestockApi? _livestock;
  final Profile? Function() _profile;

  @override
  final bool clinicalWritesEnabled;

  @override
  bool get recentCareEnabled => clinicalWritesEnabled;

  Never _invalid() => throw AuthFailure(AuthProblem.invalidResponse);

  String _id(Object? value) {
    if (value is String && isUuid(value)) return value;
    _invalid();
  }

  String _text(Object? value) {
    if (value is String && value.isNotEmpty) return value;
    _invalid();
  }

  int _count(Object? value) {
    if (value is int && value >= 0) return value;
    _invalid();
  }

  String _date(Object? value, {bool civil = false}) {
    final text = _text(value);
    if (civil ? !CivilDates.valid(text) : Instants.parse(text) == null) _invalid();
    return text;
  }

  Map<dynamic, dynamic> _map(Object? value) {
    if (value is! Map) _invalid();
    return value;
  }

  List<dynamic> _list(Object? value) {
    if (value is! List) _invalid();
    return value;
  }

  Future<T> _mapped<T>(Future<T> Function() block) async {
    try {
      return await block();
    } on AuthFailure {
      rethrow;
    } catch (_) {
      _invalid();
    }
  }

  Profile _role(Role expected) {
    final profile = _profile();
    if (profile == null) throw AuthFailure(AuthProblem.relogin);
    if (profile.role != expected) throw AuthFailure(AuthProblem.forbidden, status: 403);
    return profile;
  }

  void _checkClinicalIdentity(Profile me) {
    final current = _profile();
    if (current?.id != me.id || current?.role != me.role) {
      throw AuthFailure(AuthProblem.relogin);
    }
  }

  BasicCare _basicCare(Map<dynamic, dynamic> dto, {bool includeClinical = false}) => BasicCare(
        id: _id(dto['id']),
        animalId: _id(dto['animalId']),
        title: _text(dto['title']),
        description: _text(dto['description']),
        date: _date(dto['attentionDate'], civil: true),
        veterinarianId: _id(dto['veterinarianId']),
        vetName: _text(dto['vetName']),
        treatments: includeClinical
            ? (dto['treatments'] as List? ?? const [])
                .map((item) => _map(item))
                .map((item) => CareTreatment(
                      description: _text(item['description']),
                      date: _date(item['date'], civil: true),
                      name: (item['name'] as String?)?.trim().isNotEmpty == true
                          ? item['name'] as String
                          : null,
                    ))
                .toList()
            : const [],
        vaccinations: includeClinical
            ? (dto['vaccinations'] as List? ?? const [])
                .map((item) => _map(item))
                .map((item) => CareVaccination(
                      name: _text(item['name']),
                      date: _date(item['date'], civil: true),
                      observations: (item['observations'] as String?)?.trim().isNotEmpty == true
                          ? item['observations'] as String
                          : null,
                    ))
                .toList()
            : const [],
        instructions: includeClinical && dto['instructions'] != null
            ? CareInstructions(
                content: _text(_map(dto['instructions'])['content']),
                authorName: (_map(dto['instructions'])['authorName'] as String?)?.trim().isNotEmpty == true
                    ? _map(dto['instructions'])['authorName'] as String
                    : null,
                updatedAt: _map(dto['instructions'])['updatedAt'] as String?,
              )
            : null,
        version: dto['version'] == null ? null : _count(dto['version']),
      );

  Invitation _invitation(Map<dynamic, dynamic> dto, String expectedStatus) {
    final status = _text(dto['status']);
    if (status != expectedStatus) _invalid();
    final delivery = _text(dto['emailDelivery']);
    if (delivery != 'SENT' && delivery != 'UNCONFIRMED') _invalid();
    return Invitation(
      id: _id(dto['invitationId']),
      email: _text(dto['vetEmail']),
      status: status,
      delivery: delivery,
      sentAt: _date(dto['sentAt']),
    );
  }

  @override
  Future<List<VetLink>> links() => _mapped(() async {
        final me = _profile() ?? (throw AuthFailure(AuthProblem.relogin));
        final dto = _map(await _requests.execute((token) => _api.links(token)));
        final list = _list(dto['links']);
        if (_count(dto['activeLinksCount']) != list.length) _invalid();
        final result = list.map((item) {
          final link = _map(item);
          if (link['status'] != 'ACTIVA') _invalid();
          final farmer = _id(link['farmerId']);
          final vet = _id(link['vetId']);
          if ((me.role == Role.GANADERO && farmer != me.id) ||
              (me.role == Role.VETERINARIO && vet != me.id)) {
            _invalid();
          }
          return VetLink(
            id: _id(link['linkId']),
            farmerId: farmer,
            farmerName: _text(link['farmerName']),
            vetId: vet,
            vetName: _text(link['vetName']),
            linkedAt: _date(link['linkedAt']),
          );
        }).toList();
        if (result.map((link) => link.id).toSet().length != result.length) _invalid();
        return result;
      });

  @override
  Future<Invitation> invite(String email, String language) => _mapped(() async {
        _role(Role.GANADERO);
        if (!validVetEmail(email)) {
          throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');
        }
        final data = _map(await _requests.execute(
          (token) => _api.invite(token, language == 'en' ? 'en' : 'es', {'vetEmail': email.trim()}),
          expected: 201,
        ));
        return _invitation(data, 'PENDIENTE');
      });

  @override
  Future<List<PendingInvitation>> pending() => _mapped(() async {
        _role(Role.VETERINARIO);
        final data = _list(await _requests.execute((token) => _api.pending(token)));
        final result = data
            .map((item) => _map(item))
            .map((item) => PendingInvitation(
                  id: _id(item['invitationId']),
                  farmerName: _text(item['farmerName']),
                  sentDate: _date(item['sentDate'], civil: true),
                ))
            .toList();
        if (result.map((item) => item.id).toSet().length != result.length) _invalid();
        return result;
      });

  @override
  Future<Invitation> respond(String id, bool accept) => _mapped(() async {
        _role(Role.VETERINARIO);
        final target = _id(id);
        final data = _map(await _requests.execute(
          (token) => _api.respond(token, target, {'action': accept ? 'ACCEPT' : 'REJECT'}),
        ));
        final invitation = _invitation(data, accept ? 'ACEPTADA' : 'RECHAZADA');
        if (invitation.id != target) _invalid();
        return invitation;
      });

  @override
  Future<List<LinkedFarmer>> farmers() => _mapped(() async {
        _role(Role.VETERINARIO);
        final dto = _map(await _requests.execute((token) => _api.farmers(token)));
        final list = _list(dto['farmers']);
        if (_count(dto['activeLinksCount']) != list.length) _invalid();
        final result = list
            .map((item) => _map(item))
            .map((item) => LinkedFarmer(
                  id: _id(item['farmerId']),
                  name: _text(item['farmerName']),
                  animals: _count(item['animalsCount']),
                  farms: _list(item['farms'])
                      .map((farm) => _map(farm))
                      .map((farm) => LinkedFarm(
                            id: _id(farm['farmId']),
                            name: _text(farm['farmName']),
                            animals: _count(farm['animalsCount']),
                          ))
                      .toList(),
                ))
            .toList();
        if (result.map((farmer) => farmer.id).toSet().length != result.length) _invalid();
        return result;
      });

  @override
  Future<LinkCapacity> capacity() => _mapped(() async {
        final me = _role(Role.VETERINARIO);
        final dto = _map(await _requests.execute((token) => _api.capacity(token)));
        final vetId = _id(dto['vetId']);
        if (vetId != me.id) _invalid();
        final allowed = dto['allowedRanchers'];
        final active = dto['activeLinks'];
        if (allowed is! int || allowed < 0 || active is! int || active < 0) _invalid();
        return LinkCapacity(
          vetId: vetId,
          allowed: allowed,
          active: active,
          revision: _count(dto['lastPlanRevision']),
        );
      });

  @override
  Future<void> revoke(String id) => _mapped(() async {
        _role(Role.GANADERO);
        final target = _id(id);
        final dto = _map(await _requests.execute((token) => _api.revoke(token, target)));
        if (_id(dto['linkId']) != target || dto['status'] != 'REVOCADA') _invalid();
        _date(dto['revokedAt']);
      });

  HomeVisit _homeVisit(Map<dynamic, dynamic> dto) {
    final animalId = _id(dto['animalId']);
    final farmerId = _id(dto['farmerId']);
    final type = _text(dto['type']);
    final status = _text(dto['status']);
    if (type != 'VISITA' && type != 'CONTROL') _invalid();
    if (status != 'PROGRAMADA' && status != 'COMPLETADA' && status != 'CANCELADA') _invalid();
    if (dto['attentionId'] != null && status != 'COMPLETADA') _invalid();
    return HomeVisit(
      id: _id(dto['id']),
      animal: dto['animalName'] as String?,
      farmer: _text(dto['farmerName']),
      time: _visitInstant(dto['scheduledAt']),
      status: status,
      reason: dto['reason'] as String?,
      animalId: animalId,
      farmerId: farmerId,
      type: type,
      attentionId: dto['attentionId'] == null ? null : _id(dto['attentionId']),
    );
  }

  int _visitInstant(Object? value) {
    final stamp = _text(value);
    final match = RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,9})?Z$').firstMatch(stamp);
    if (match == null) _invalid();
    return Instants.parse(stamp)!;
  }

  @override
  Future<List<HomeVisit>> todayVisits(VisitDay day) => _mapped(() async {
        _role(Role.VETERINARIO);
        final data = _list(await _requests.execute(
          (token) => _api.visits(token, day.utc(day.start), day.utc(day.end)),
        ));
        final result = data.map((item) => _homeVisit(_map(item))).toList();
        if (result.map((visit) => visit.id).toSet().length != result.length) _invalid();
        return result.where((visit) => day.contains(visit.time)).toList()
          ..sort((a, b) => a.time.compareTo(b.time));
      });

  @override
  Future<List<FarmerVisit>> upcomingVisits() => _mapped(() async {
        final me = _role(Role.GANADERO);
        final data = _list(await _requests.execute((token) => _api.upcomingVisits(token)));
        final result = data.map((item) {
          final dto = _map(item);
          final time = _visitInstant(dto['scheduledAt']);
          if (dto['status'] != 'PROGRAMADA') _invalid();
          final type = dto['type'];
          if (type != 'VISITA' && type != 'CONTROL') _invalid();
          return FarmerVisit(
            visit: HomeVisit(
              id: _id(dto['id']),
              animal: _text(dto['animalName']),
              farmer: _text(dto['farmerName']),
              time: time,
              status: dto['status'] as String,
              reason: dto['reason'] as String?,
              animalId: _id(dto['animalId']),
              farmerId: me.id,
              type: type as String,
            ),
            animalCode: _text(dto['animalCode']),
            vetName: _text(dto['vetName']),
          );
        }).toList();
        final current = _profile();
        if (current?.id != me.id || current?.role != Role.GANADERO) {
          throw AuthFailure(AuthProblem.relogin);
        }
        if (result.map((item) => item.visit.id).toSet().length != result.length) _invalid();
        result.sort((a, b) {
          final byTime = a.visit.time.compareTo(b.visit.time);
          return byTime != 0 ? byTime : a.visit.id.compareTo(b.visit.id);
        });
        return result;
      });

  @override
  Future<String> scheduleVisit(String farmerId, String animalId, String scheduledAt, String reason) =>
      _mapped(() async {
        _role(Role.VETERINARIO);
        if (reason.trim().isEmpty || reason.length > 255) {
          throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');
        }
        final raw = _date(scheduledAt);
        final parsed = Instants.parse(raw)!;
        if (parsed <= DateTime.now().millisecondsSinceEpoch) {
          throw AuthFailure(AuthProblem.server, status: 400, code: 'INVALID_DATE');
        }
        await animal(farmerId, animalId);
        final dto = _map(await _requests.execute(
          (token) => _api.scheduleVisit(token, {
            'animalId': _id(animalId),
            'scheduledAt': scheduledAt,
            'reason': reason,
          }),
          expected: 201,
        ));
        if (_id(dto['animalId']) != animalId ||
            _id(dto['farmerId']) != farmerId ||
            dto['type'] != 'VISITA' ||
            dto['status'] != 'PROGRAMADA' ||
            _date(dto['scheduledAt']) != scheduledAt ||
            dto['reason'] != reason) {
          _invalid();
        }
        return _id(dto['id']);
      });

  @override
  Future<HomeVisit> rescheduleVisit(HomeVisit visit, int scheduledAt) => _mapped(() async {
        final me = _role(Role.VETERINARIO);
        final now = DateTime.now().millisecondsSinceEpoch;
        final target = _id(visit.id);
        if (displayStatus(visit, now) != VisitDisplayStatus.overdue || !hasCareRegistrationContext(visit)) {
          throw AuthFailure(AuthProblem.server, status: 409, code: 'INVALID_STATE_TRANSITION');
        }
        if (scheduledAt <= now || scheduledAt % 1000 != 0) {
          throw AuthFailure(AuthProblem.server, status: 400, code: 'INVALID_DATE');
        }
        final request = {'scheduledAt': VisitDay.current(now: scheduledAt).utc(scheduledAt)};
        final dto = _map(await _requests.execute((token) => _api.rescheduleVisit(token, target, request)));
        final current = _profile();
        if (current?.id != me.id || current?.role != me.role) throw AuthFailure(AuthProblem.relogin);
        if (_id(dto['id']) != target ||
            _id(dto['animalId']) != visit.animalId ||
            _id(dto['farmerId']) != visit.farmerId ||
            dto['type'] != visit.type ||
            dto['reason'] != visit.reason ||
            dto['status'] != 'PROGRAMADA' ||
            _visitInstant(dto['scheduledAt']) != scheduledAt) {
          _invalid();
        }
        return HomeVisit(
          id: visit.id,
          animal: visit.animal,
          farmer: visit.farmer,
          time: scheduledAt,
          status: visit.status,
          reason: visit.reason,
          animalId: visit.animalId,
          farmerId: visit.farmerId,
          type: visit.type,
          attentionId: visit.attentionId,
        );
      });

  @override
  Future<BasicCare> care(String id, String animalId) => _mapped(() async {
        final target = _id(animalId);
        final me = _profile() ?? (throw AuthFailure(AuthProblem.relogin));
        final care = _basicCare(
          _map(await _requests.execute((token) => _api.care(token, _id(id)))),
          includeClinical: true,
        );
        if (care.id != id || care.animalId != target) _invalid();
        _checkClinicalIdentity(me);
        return care;
      });

  @override
  Future<List<CareSummary>> medicalHistory(String animalId) => _mapped(() async {
        final me = _profile() ?? (throw AuthFailure(AuthProblem.relogin));
        final target = _id(animalId);
        final data = _list(await _requests.execute((token) => _api.medicalHistory(token, target)));
        final rows = data.map((item) {
          final care = _basicCare(_map(item));
          if (care.animalId != target) _invalid();
          return CareSummary(
            id: care.id,
            title: care.title,
            vetName: care.vetName,
            date: care.date,
            summary: care.description,
          );
        }).toList();
        if (rows.map((row) => row.id).toSet().length != rows.length) _invalid();
        _checkClinicalIdentity(me);
        return sortCareSummaries(rows);
      });

  @override
  Future<BasicCare> createCare(String farmerId, NewBasicCare input) => _mapped(() async {
        final me = _role(Role.VETERINARIO);
        final maxDate = clinicalDateLimit();
        if (!careInputValid(input, today: maxDate) || !draftValid(input.draft, today: maxDate)) {
          throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');
        }
        if ((!input.draft.isEmpty || input.visitId != null) && !clinicalWritesEnabled) {
          throw AuthFailure(AuthProblem.forbidden, status: 403);
        }
        await animal(farmerId, input.animalId);
        _checkClinicalIdentity(me);
        final treatments = input.draft.treatments
            .map((item) => {
                  'name': item.name!.trim(),
                  'description': item.description.trim(),
                  'appliedDate': item.date,
                })
            .toList();
        final vaccinations = input.draft.vaccinations
            .map((item) => {
                  'name': item.name.trim(),
                  'appliedDate': item.date,
                  'observations': (item.observations?.trim().isEmpty ?? true) ? null : item.observations!.trim(),
                })
            .toList();
        final careItems = input.draft.careItems.map((item) => {'content': item.trim()}).toList();
        final result = _basicCare(
          _map(await _requests.execute(
            (token) => _api.createCare(token, {
              'animalId': input.animalId,
              'title': input.title,
              'description': input.description,
              'attentionDate': input.date,
              if (treatments.isNotEmpty) 'treatments': treatments,
              if (vaccinations.isNotEmpty) 'vaccinations': vaccinations,
              if (careItems.isNotEmpty) 'careItems': careItems,
              'visitId': input.visitId == null ? null : _id(input.visitId),
            }),
            expected: 201,
          )),
          includeClinical: !input.draft.isEmpty,
        );
        _checkClinicalIdentity(me);
        if (result.animalId != input.animalId ||
            result.veterinarianId != me.id ||
            result.title != input.title.trim() ||
            result.description != input.description ||
            result.date != input.date) {
          _invalid();
        }
        if (!input.draft.isEmpty) {
          if (result.version == null ||
              !_sameTreatments(result.treatments, treatments) ||
              !_sameVaccinations(result.vaccinations, vaccinations)) {
            _invalid();
          }
        }
        return result;
      });

  bool _sameTreatments(List<CareTreatment> actual, List<Map<String, dynamic>> expected) {
    if (actual.length != expected.length) return false;
    final counts = <String, int>{};
    for (final item in actual) {
      final key = '${item.description}|${item.date}|${item.name}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    for (final item in expected) {
      final key = '${item['description']}|${item['appliedDate']}|${item['name']}';
      final count = counts[key];
      if (count == null || count == 0) return false;
      counts[key] = count - 1;
    }
    return true;
  }

  bool _sameVaccinations(List<CareVaccination> actual, List<Map<String, dynamic>> expected) {
    if (actual.length != expected.length) return false;
    final counts = <String, int>{};
    for (final item in actual) {
      final key = '${item.name}|${item.date}|${item.observations}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    for (final item in expected) {
      final key = '${item['name']}|${item['appliedDate']}|${item['observations']}';
      final count = counts[key];
      if (count == null || count == 0) return false;
      counts[key] = count - 1;
    }
    return true;
  }

  @override
  Future<BasicCare> editCare(BasicCare original, NewBasicCare input) => _mapped(() async {
        final me = _role(Role.VETERINARIO);
        final version = original.version;
        if (!clinicalWritesEnabled ||
            version == null ||
            original.veterinarianId != me.id) {
          throw AuthFailure(AuthProblem.forbidden, status: 403);
        }
        if (original.animalId != input.animalId ||
            !input.draft.isEmpty ||
            input.visitId != null ||
            !careInputValid(input)) {
          throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');
        }
        final latest = await care(original.id, original.animalId);
        if (latest.veterinarianId != me.id) throw AuthFailure(AuthProblem.forbidden, status: 403);
        if (latest.version != version) {
          throw AuthFailure(AuthProblem.server, status: 409, code: 'ATTENTION_VERSION_CONFLICT');
        }
        _checkClinicalIdentity(me);
        final updated = _basicCare(
          _map(await _requests.execute(
            (token) => _api.editCare(token, latest.id, {
              'expectedVersion': version,
              'title': input.title,
              'description': input.description,
              'attentionDate': input.date,
            }),
          )),
          includeClinical: true,
        );
        _checkClinicalIdentity(me);
        if (updated.id != latest.id ||
            updated.animalId != latest.animalId ||
            updated.veterinarianId != me.id ||
            updated.version != version + 1 ||
            updated.title != input.title.trim() ||
            updated.description != input.description ||
            updated.date != input.date) {
          _invalid();
        }
        return updated;
      });

  CareItem _careItem(Map<dynamic, dynamic> dto, String attentionId) {
    final source = CareItemSource.values.where((entry) => entry.name == dto['source']).firstOrNull;
    if (source == null) _invalid();
    final attention = _id(dto['attentionId']);
    if (attention != attentionId) _invalid();
    return CareItem(
      id: _id(dto['id']),
      attentionId: attention,
      content: _text(dto['content']),
      authorId: _id(dto['authorId']),
      authorName: (dto['authorName'] as String?)?.trim().isNotEmpty == true ? dto['authorName'] as String : null,
      createdAt: _date(dto['createdAt']),
      source: source,
    );
  }

  @override
  Future<List<CareItem>> careItems(String attentionId) => _mapped(() async {
        final me = _profile() ?? (throw AuthFailure(AuthProblem.relogin));
        final target = _id(attentionId);
        final data = _list(await _requests.execute((token) => _api.careItems(token, target)));
        final items = data.map((item) => _careItem(_map(item), target)).toList();
        _checkClinicalIdentity(me);
        if (items.map((item) => item.id).toSet().length != items.length) _invalid();
        return items;
      });

  @override
  Future<CareItem> addCareItem(String attentionId, String animalId, String content) => _mapped(() async {
        final me = _role(Role.VETERINARIO);
        if (!clinicalWritesEnabled) throw AuthFailure(AuthProblem.forbidden, status: 403);
        if (!careItemValid(content)) {
          throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');
        }
        final attention = await care(attentionId, animalId);
        if (attention.version == null || attention.veterinarianId != me.id) {
          throw AuthFailure(AuthProblem.forbidden, status: 403);
        }
        _checkClinicalIdentity(me);
        final trimmed = content.trim();
        final item = _careItem(
          _map(await _requests.execute(
            (token) => _api.addCareItem(token, attention.id, {'content': trimmed}),
            expected: 201,
          )),
          attention.id,
        );
        _checkClinicalIdentity(me);
        if (item.authorId != me.id ||
            item.content != trimmed ||
            item.source != CareItemSource.INDEPENDENT) {
          _invalid();
        }
        return item;
      });

  Future<BasicCare> _writableCare(Profile me, BasicCare original, {bool needsAuthor = true}) async {
    if (!clinicalWritesEnabled) throw AuthFailure(AuthProblem.forbidden, status: 403);
    final latest = await care(original.id, original.animalId);
    _checkClinicalIdentity(me);
    if (needsAuthor && latest.veterinarianId != me.id) {
      throw AuthFailure(AuthProblem.forbidden, status: 403);
    }
    return latest;
  }

  Never _clinicalInputError() =>
      throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');

  @override
  Future<void> addTreatment(BasicCare original, CareTreatment treatment) => _mapped(() async {
    final me = _role(Role.VETERINARIO);
    if (!treatmentValid(treatment, clinicalDateLimit())) _clinicalInputError();
    final latest = await _writableCare(me, original);
    await _requests.execute(
      (token) => _api.addTreatment(token, latest.id, {
        'name': treatment.name?.trim(),
        'description': treatment.description.trim(),
        'appliedDate': treatment.date,
      }),
    );
    _checkClinicalIdentity(me);
  });

  @override
  Future<void> addVaccination(BasicCare original, CareVaccination vaccination) => _mapped(() async {
    final me = _role(Role.VETERINARIO);
    if (!vaccinationValid(vaccination, clinicalDateLimit())) _clinicalInputError();
    final latest = await _writableCare(me, original);
    await _requests.execute(
      (token) => _api.addVaccination(token, latest.id, {
        'name': vaccination.name.trim(),
        'appliedDate': vaccination.date,
        'observations': vaccination.observations?.trim(),
      }),
    );
    _checkClinicalIdentity(me);
  });

  @override
  Future<void> saveInstructions(BasicCare original, String content) => _mapped(() async {
    final me = _role(Role.VETERINARIO);
    if (!careItemValid(content)) _clinicalInputError();
    final latest = await _writableCare(me, original);
    if (latest.instructions?.content != original.instructions?.content ||
        latest.instructions?.updatedAt != original.instructions?.updatedAt) {
      throw AuthFailure(AuthProblem.server, status: 409, code: 'ATTENTION_VERSION_CONFLICT');
    }
    final editing = latest.instructions != null;
    final submitted = content.trim();
    final dto = _map(await _requests.execute(
      (token) => _api.saveInstructions(token, latest.id, submitted, editing: editing),
      expected: editing ? 200 : 201,
    ));
    _checkClinicalIdentity(me);
    if (dto['content'] != submitted) _invalid();
  });

  @override
  Future<void> scheduleFollowUp(BasicCare original, int scheduledAt, String reason) => _mapped(() async {
    final me = _role(Role.VETERINARIO);
    if (scheduledAt <= DateTime.now().millisecondsSinceEpoch ||
        reason.trim().isEmpty || reason.trim().length > 255) {
      _clinicalInputError();
    }
    final latest = await _writableCare(me, original, needsAuthor: false);
    final dto = _map(await _requests.execute(
      (token) => _api.scheduleFollowUp(token, {
        'attentionId': latest.id,
        'scheduledAt': Instants.wire(scheduledAt),
        'reason': reason.trim(),
      }),
      expected: 201,
    ));
    _checkClinicalIdentity(me);
    _id(dto['id']);
    if (_id(dto['animalId']) != latest.animalId ||
        dto['type'] != 'CONTROL' ||
        dto['status'] != 'PROGRAMADA' ||
        _visitInstant(dto['scheduledAt']) != scheduledAt) {
      _invalid();
    }
  });
  @override
  Future<RecentCarePage> recentCare(int page, int size) => _mapped(() async {
        final me = _role(Role.GANADERO);
        if (!recentCareEnabled) throw AuthFailure(AuthProblem.forbidden, status: 403);
        final dto = _map(await _requests.execute((token) => _api.recentCare(token, page, size)));
        _checkClinicalIdentity(me);
        final rows = _list(dto['content']);
        final hasNext = dto['hasNext'];
        if (hasNext is! bool) _invalid();
        if (dto['page'] != page || dto['size'] != size || rows.length > size || (hasNext && rows.length != size)) {
          _invalid();
        }
        final entries = rows.map((item) {
          final row = _map(item);
          _id(row['veterinarianId']);
          _date(row['careCreatedAt']);
          final name = row['animalName'];
          return RecentCare(
            animalId: _id(row['animalId']),
            animalName: name is String && name.trim().isNotEmpty ? name : null,
            summary: CareSummary(
              id: _id(row['attentionId']),
              title: _text(row['title']),
              vetName: _text(row['vetName']),
              date: _date(row['attentionDate'], civil: true),
              summary: _text(row['summary']),
            ),
          );
        }).toList();
        if (entries.map((entry) => entry.summary.id).toSet().length != entries.length) _invalid();
        return RecentCarePage(entries: entries, hasNext: hasNext);
      });

  // ---------------------------------------------------------------------------
  // Veterinarian-scoped livestock reads.
  // ---------------------------------------------------------------------------

  Future<LinkedFarmer> _allowedFarmer(String farmerId) async {
    _role(Role.VETERINARIO);
    final target = _id(farmerId);
    final all = await farmers();
    final farmer = all.where((entry) => entry.id == target).firstOrNull;
    if (farmer == null) throw AuthFailure(AuthProblem.forbidden, status: 403);
    return farmer;
  }

  @override
  Future<List<Farm>> farms(String farmerId) => _mapped(() async {
        final owner = await _allowedFarmer(farmerId);
        final wire = _livestock ?? _invalid();
        final data = _list(await _requests.execute((token) => wire.farms(token)));
        final result = <Farm>[];
        for (final item in data) {
          final dto = _map(item);
          _id(dto['ownerId']);
          final id = _id(dto['id']);
          if (dto['ownerId'] != owner.id) continue;
          if (!owner.farms.any((farm) => farm.id == id)) _invalid();
          result.add(Farm(
            id: id,
            name: _text(dto['name']),
            location: dto['location'] as String?,
            ownerId: owner.id,
            createdAt: _date(dto['createdAt']),
          ));
        }
        if (result.map((farm) => farm.id).toSet().length != result.length) _invalid();
        return result;
      });

  @override
  Future<Inventory> animals(String farmerId) => _mapped(() async {
        final owner = await _allowedFarmer(farmerId);
        final wire = _livestock ?? _invalid();
        var active = 0;
        final animals = <AnimalSummary>[];
        for (final farm in owner.farms) {
          final dto = _map(await _requests.execute(
            (token) => wire.farmAnimals(token, farm.id),
          ));
          active += _count(dto['totalActive']);
          for (final item in _list(dto['content'])) {
            final animal = _map(item);
            if (animal['ownerId'] != owner.id || animal['farmId'] != farm.id) _invalid();
            animals.add(_summary(animal));
          }
        }
        if (animals.map((animal) => animal.id).toSet().length != animals.length) _invalid();
        return Inventory(
          totalActive: active,
          content: animals,
          farmNames: {for (final farm in owner.farms) farm.id: farm.name},
        );
      });

  AnimalSummary _summary(Map<dynamic, dynamic> dto) {
    final status = AnimalStatus.values.where((entry) => entry.name == dto['status']).firstOrNull;
    if (status == null) _invalid();
    return AnimalSummary(
      id: _id(dto['id']),
      code: _text(dto['code']),
      name: dto['name'] as String?,
      species: _text(dto['species']),
      speciesId: _id(dto['speciesId']),
      status: status,
      farmId: _id(dto['farmId']),
      ownerId: _id(dto['ownerId']),
      version: _count(dto['version']),
    );
  }

  @override
  Future<AnimalDetail> animal(String farmerId, String animalId) => _mapped(() async {
        final owner = await _allowedFarmer(farmerId);
        final wire = _livestock ?? _invalid();
        final target = _id(animalId);
        final dto = _map(await _requests.execute((token) => wire.animal(token, target)));
        final farm = _id(dto['farmId']);
        if (_id(dto['id']) != target || !owner.farms.any((entry) => entry.id == farm)) {
          throw AuthFailure(AuthProblem.forbidden, status: 403);
        }
        final species = _id(dto['speciesId']);
        final birth = dto['birthDate'] as String?;
        if (birth != null &&
            animalInputErrors(NewAnimal(
              farmId: farm,
              speciesId: species,
              sex: AnimalSex.DESCONOCIDO,
              birthDate: birth,
            )).contains('birthDate')) {
          _invalid();
        }
        final sex = AnimalSex.values.where((entry) => entry.name == dto['sex']).firstOrNull;
        final status = AnimalStatus.values.where((entry) => entry.name == dto['status']).firstOrNull;
        if (sex == null || status == null) _invalid();
        return AnimalDetail(
          id: target,
          code: _text(dto['code']),
          name: dto['name'] as String?,
          species: _text(dto['species']),
          speciesId: species,
          sex: sex,
          breed: dto['breed'] as String?,
          birthDate: birth,
          status: status,
          farmId: farm,
          farmName: _text(dto['farmName']),
          version: _count(dto['version']),
          photoUrl: dto['photoUrl'] as String?,
          recentCare: LivestockRepositoryImpl.decodeRecentCare(dto['recentAttentions']),
          attentionsCount: dto['attentionsCount'] == null ? null : _count(dto['attentionsCount']),
        );
      });

  @override
  Future<List<AnimalObservation>> observations(String farmerId, String animalId) => _mapped(() async {
        await animal(farmerId, animalId);
        final wire = _livestock ?? _invalid();
        final target = _id(animalId);
        final data = _list(await _requests.execute((token) => wire.observations(token, target)));
        final items = data.map((item) {
          final dto = _map(item);
          final date = dto['date'] as String?;
          if (date != null && !CivilDates.valid(date)) _invalid();
          final author = dto['authorName'];
          return AnimalObservation(
            id: _id(dto['id']),
            text: _text(dto['text']),
            authorName: author is String && author.isNotEmpty ? author : null,
            date: date,
          );
        }).toList();
        if (items.map((item) => item.id).toSet().length != items.length) _invalid();
        return items;
      });
}
