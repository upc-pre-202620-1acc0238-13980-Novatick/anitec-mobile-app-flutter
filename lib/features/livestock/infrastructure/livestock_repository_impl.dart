import '../../../core/date_utils.dart';
import '../../../core/network/authorized_requests.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/livestock_repository.dart';
import 'livestock_api.dart';

class LivestockRepositoryImpl implements LivestockRepository {
  LivestockRepositoryImpl(this._api, this._requests, this._owner);

  final LivestockApi _api;
  final AuthorizedRequests _requests;
  final String? Function() _owner;

  static Never _invalid() => throw AuthFailure(AuthProblem.invalidResponse);

  static String _id(Object? value) {
    if (value is String && isUuid(value)) return value;
    _invalid();
  }

  static String _text(Object? value) {
    if (value is String && value.isNotEmpty) return value;
    _invalid();
  }

  String _instant(Object? value) {
    final text = _text(value);
    if (Instants.parse(text) == null) _invalid();
    return text;
  }

  int _count(Object? value) {
    if (value is int && value >= 0) return value;
    _invalid();
  }

  String _owned(Object? value) {
    final id = _id(value);
    if (id != _owner()) _invalid();
    return id;
  }

  AnimalStatus _status(Object? value) {
    final text = _text(value);
    final status = AnimalStatus.values.where((entry) => entry.name == text).firstOrNull;
    if (status == null) _invalid();
    return status;
  }

  AnimalSex _sex(Object? value) {
    final text = _text(value);
    final sex = AnimalSex.values.where((entry) => entry.name == text).firstOrNull;
    if (sex == null) _invalid();
    return sex;
  }

  static Map<dynamic, dynamic> _map(Object? data) {
    if (data is! Map) _invalid();
    return data;
  }

  static List<dynamic> _list(Object? data) {
    if (data is! List) _invalid();
    return data;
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

  Farm _farm(Map<dynamic, dynamic> dto) => Farm(
        id: _id(dto['id']),
        name: _text(dto['name']),
        location: dto['location'] as String?,
        ownerId: _owned(dto['ownerId']),
        createdAt: _instant(dto['createdAt']),
      );

  @override
  Future<List<Farm>> farms() => _mapped(() async {
        final data = _list(await _requests.execute((token) => _api.farms(token)));
        return data.map((item) => _farm(_map(item))).toList();
      });

  @override
  Future<Farm> farm(String id) => _mapped(() async {
        _id(id);
        final farm = _farm(_map(await _requests.execute((token) => _api.farm(token, id))));
        if (farm.id != id) _invalid();
        return farm;
      });

  @override
  Future<Farm> createFarm(String name, String? location) async {
    if (name.trim().isEmpty || name.length > 150 || (location?.length ?? 0) > 255) {
      throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');
    }
    return _mapped(() async {
      final trimmed = location?.trim();
      final data = _map(await _requests.execute(
        (token) => _api.createFarm(token, {
          'name': name.trim(),
          'location': trimmed == null || trimmed.isEmpty ? null : trimmed,
        }),
        expected: 201,
      ));
      return _farm(data);
    });
  }

  @override
  Future<List<Species>> species() => _mapped(() async {
        final data = _list(await _requests.execute((token) => _api.species(token)));
        return data
            .map((item) => _map(item))
            .map((dto) => Species(
                  id: _id(dto['id']),
                  name: _text(dto['name']),
                  description: dto['description'] as String?,
                  photoUrl: dto['photoUrl'] as String?,
                ))
            .toList();
      });

  @override
  Future<Capacity> capacity() => _mapped(() async {
        final dto = _map(await _requests.execute((token) => _api.capacity(token)));
        return Capacity(
          ownerId: _owned(dto['ownerId']),
          allowedAnimals: _count(dto['allowedAnimals']),
          activeAnimals: _count(dto['activeAnimals']),
          lastPlanRevision: _count(dto['lastPlanRevision']),
        );
      });

  AnimalSummary _summary(Map<dynamic, dynamic> dto) => AnimalSummary(
        id: _id(dto['id']),
        code: _text(dto['code']),
        name: dto['name'] as String?,
        species: _text(dto['species']),
        speciesId: _id(dto['speciesId']),
        status: _status(dto['status']),
        farmId: _id(dto['farmId']),
        ownerId: _owned(dto['ownerId']),
        version: _count(dto['version']),
      );

  @override
  Future<Inventory> inventory(InventoryFilter filter) => _mapped(() async {
        if (filter.species != null) _id(filter.species);
        if (filter.farmId != null) _id(filter.farmId);
        final data = _map(await _requests.execute(
          (token) => filter.farmId == null
              ? _api.inventory(
                  token,
                  search: filter.search.trim().isEmpty ? null : filter.search,
                  speciesId: filter.species,
                  status: filter.status?.name,
                )
              : _api.farmAnimals(
                  token,
                  filter.farmId!,
                  search: filter.search.trim().isEmpty ? null : filter.search,
                  speciesId: filter.species,
                  status: filter.status?.name,
                ),
        ));
        final content = _list(data['content']);
        return Inventory(
          totalActive: _count(data['totalActive']),
          content: content.map((item) => _summary(_map(item))).map((animal) {
            if (filter.farmId != null && animal.farmId != filter.farmId) _invalid();
            return animal;
          }).toList(),
        );
      });

  @override
  Future<AnimalSummary> createAnimal(NewAnimal input) async {
    final errors = animalInputErrors(input);
    if (errors.isNotEmpty) {
      throw AuthFailure(
        AuthProblem.server,
        status: 400,
        code: 'VALIDATION_ERROR',
        fields: errors.map((field) => MapEntry(field, 'invalid')).toList(),
      );
    }
    return _mapped(() async {
      final data = _map(await _requests.execute(
        (token) => _api.createAnimal(token, {
          'farmId': input.farmId,
          'code': input.code?.trim().isEmpty ?? true ? null : input.code!.trim(),
          'speciesId': input.speciesId,
          'sex': input.sex.name,
          'name': input.name?.trim().isEmpty ?? true ? null : input.name,
          'breed': input.breed?.trim().isEmpty ?? true ? null : input.breed,
          'birthDate': input.birthDate,
          'photoUrl': input.photoUrl,
        }),
        expected: 201,
      ));
      final animal = _summary(data);
      if (animal.farmId != input.farmId ||
          animal.speciesId != input.speciesId ||
          animal.status != AnimalStatus.ACTIVO) {
        _invalid();
      }
      return animal;
    });
  }

  @override
  Future<AnimalSummary> updateAnimal(String id, AnimalEdit input) => _mapped(() async {
        _id(id);
        final data = _map(await _requests.execute(
          (token) => _api.updateAnimal(token, id, {
            'code': input.code.trim(),
            'speciesId': input.speciesId,
            'sex': input.sex.name,
            'name': input.name,
            'breed': input.breed,
            'birthDate': input.birthDate,
            'photoUrl': input.photoUrl,
            'version': input.version,
          }),
        ));
        final animal = _summary(data);
        if (animal.id != id || animal.speciesId != input.speciesId || animal.version <= input.version) {
          _invalid();
        }
        return animal;
      });

  @override
  Future<AnimalDeactivation> deactivateAnimal(String id) => _mapped(() async {
        _id(id);
        final data = _map(await _requests.execute((token) => _api.deactivateAnimal(token, id)));
        if (_id(data['id']) != id || data['status'] != AnimalStatus.INACTIVO.name) _invalid();
        return AnimalDeactivation(id, AnimalStatus.INACTIVO);
      });

  @override
  Future<AnimalDetail> animal(String id) => _mapped(() async {
        _id(id);
        final data = _map(await _requests.execute((token) => _api.animal(token, id)));
        if (_id(data['id']) != id) _invalid();
        final farmId = _id(data['farmId']);
        await farm(farmId);
        final birth = data['birthDate'] as String?;
        if (birth != null &&
            animalInputErrors(NewAnimal(
              farmId: farmId,
              speciesId: _id(data['speciesId']),
              sex: AnimalSex.DESCONOCIDO,
              birthDate: birth,
            )).contains('birthDate')) {
          _invalid();
        }
        return AnimalDetail(
          id: id,
          code: _text(data['code']),
          name: data['name'] as String?,
          species: _text(data['species']),
          speciesId: _id(data['speciesId']),
          sex: _sex(data['sex']),
          breed: data['breed'] as String?,
          birthDate: birth,
          status: _status(data['status']),
          farmId: farmId,
          farmName: _text(data['farmName']),
          version: _count(data['version']),
          photoUrl: data['photoUrl'] as String?,
          recentCare: decodeRecentCare(data['recentAttentions']),
          attentionsCount: data['attentionsCount'] == null ? null : _count(data['attentionsCount']),
        );
      });

  static List<CareSummary>? decodeRecentCare(Object? raw) {
    if (raw == null) return null;
    final items = _list(raw);
    final mapped = items.map((item) {
      final dto = _map(item);
      final id = _id(dto['id']);
      final date = dto['date'];
      if (date is! String || !CivilDates.valid(date)) _invalid();
      return CareSummary(
        id: id,
        title: _text(dto['title']),
        vetName: _text(dto['vetName']),
        date: date,
        summary: dto['summary'] as String? ?? '',
      );
    }).toList();
    if (mapped.map((item) => item.id).toSet().length != mapped.length) _invalid();
    return sortCareSummaries(mapped);
  }

  AnimalObservation _observation(Map<dynamic, dynamic> dto) {
    final date = dto['date'] as String?;
    if (date != null && !CivilDates.valid(date)) _invalid();
    final author = dto['authorName'];
    return AnimalObservation(
      id: _id(dto['id']),
      text: _text(dto['text']),
      authorName: author is String && author.isNotEmpty ? author : null,
      date: date,
    );
  }

  @override
  Future<List<AnimalObservation>> observations(String id) => _mapped(() async {
        await animal(id);
        final data = _list(await _requests.execute((token) => _api.observations(token, id)));
        final items = data.map((item) => _observation(_map(item))).toList();
        if (items.map((item) => item.id).toSet().length != items.length) _invalid();
        return items;
      });

  @override
  Future<AnimalObservation> addObservation(String id, String text) async {
    if (!validObservationText(text)) {
      throw AuthFailure(AuthProblem.server, status: 400, code: 'VALIDATION_ERROR');
    }
    return _mapped(() async {
      await animal(id);
      final data = _map(await _requests.execute(
        (token) => _api.addObservation(token, id, text),
        expected: 201,
      ));
      return _observation(data);
    });
  }
}
