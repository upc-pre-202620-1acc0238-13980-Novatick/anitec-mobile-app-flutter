// ignore_for_file: constant_identifier_names
import '../../../core/date_utils.dart';
import '../../auth/domain/auth_repository.dart';

enum AnimalSex { MACHO, HEMBRA, DESCONOCIDO }

enum AnimalStatus { ACTIVO, INACTIVO, VENDIDO, FALLECIDO }

enum CareItemSource { INDEPENDENT, LEGACY }

class Farm {
  const Farm({
    required this.id,
    required this.name,
    required this.location,
    required this.ownerId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? location;
  final String ownerId;
  final String createdAt;
}

class Species {
  const Species({required this.id, required this.name, this.description, this.photoUrl});

  final String id;
  final String name;
  final String? description;
  final String? photoUrl;
}

class AnimalSummary {
  const AnimalSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.species,
    required this.speciesId,
    required this.status,
    required this.farmId,
    required this.ownerId,
    required this.version,
  });

  final String id;
  final String code;
  final String? name;
  final String species;
  final String speciesId;
  final AnimalStatus status;
  final String farmId;
  final String ownerId;
  final int version;
}

class Inventory {
  const Inventory({required this.totalActive, required this.content, this.farmNames = const {}});

  final int totalActive;
  final List<AnimalSummary> content;
  final Map<String, String> farmNames;
}

class Capacity {
  const Capacity({
    required this.ownerId,
    required this.allowedAnimals,
    required this.activeAnimals,
    required this.lastPlanRevision,
  });

  final String ownerId;
  final int allowedAnimals;
  final int activeAnimals;
  final int lastPlanRevision;

  int get remaining => (allowedAnimals - activeAnimals).clamp(0, 1 << 62);
}

class InventoryFilter {
  const InventoryFilter({
    this.search = '',
    this.species,
    this.status = AnimalStatus.ACTIVO,
    this.farmId,
  });

  final String search;
  final String? species;
  final AnimalStatus? status;
  final String? farmId;

  InventoryFilter copyWith({
    String? search,
    String? species,
    AnimalStatus? status,
    String? farmId,
    bool clearSpecies = false,
    bool clearStatus = false,
    bool clearFarm = false,
  }) =>
      InventoryFilter(
        search: search ?? this.search,
        species: clearSpecies ? null : (species ?? this.species),
        status: clearStatus ? null : (status ?? this.status),
        farmId: clearFarm ? null : (farmId ?? this.farmId),
      );
}

class AnimalObservation {
  const AnimalObservation({required this.id, required this.text, this.authorName, this.date});

  final String id;
  final String text;
  final String? authorName;
  final String? date;
}

bool validObservationText(String text) => text.trim().isNotEmpty;

class NewAnimal {
  const NewAnimal({
    required this.farmId,
    required this.speciesId,
    required this.sex,
    this.code,
    this.name,
    this.breed,
    this.birthDate,
    this.photoUrl,
  });

  final String farmId;
  final String speciesId;
  final AnimalSex sex;
  final String? code;
  final String? name;
  final String? breed;
  final String? birthDate;
  final String? photoUrl;
}

class AnimalDetail {
  const AnimalDetail({
    required this.id,
    required this.code,
    required this.name,
    required this.species,
    required this.speciesId,
    required this.sex,
    required this.breed,
    required this.birthDate,
    required this.status,
    required this.farmId,
    required this.farmName,
    required this.version,
    required this.photoUrl,
    this.recentCare,
    this.attentionsCount,
  });

  final String id;
  final String code;
  final String? name;
  final String species;
  final String speciesId;
  final AnimalSex sex;
  final String? breed;
  final String? birthDate;
  final AnimalStatus status;
  final String farmId;
  final String farmName;
  final int version;
  final String? photoUrl;
  final List<CareSummary>? recentCare;
  final int? attentionsCount;
}

class AnimalEdit {
  const AnimalEdit({
    required this.code,
    required this.speciesId,
    required this.sex,
    required this.name,
    required this.breed,
    required this.birthDate,
    required this.photoUrl,
    required this.version,
  });

  factory AnimalEdit.from(AnimalDetail animal) => AnimalEdit(
        code: animal.code,
        speciesId: animal.speciesId,
        sex: animal.sex,
        name: animal.name,
        breed: animal.breed,
        birthDate: animal.birthDate,
        photoUrl: animal.photoUrl,
        version: animal.version,
      );

  final String code;
  final String speciesId;
  final AnimalSex sex;
  final String? name;
  final String? breed;
  final String? birthDate;
  final String? photoUrl;
  final int version;
}

class CareSummary {
  const CareSummary({
    required this.id,
    required this.title,
    required this.vetName,
    required this.date,
    required this.summary,
  });

  final String id;
  final String title;
  final String vetName;
  final String date;
  final String summary;
}

class BasicCare {
  const BasicCare({
    required this.id,
    required this.animalId,
    required this.title,
    required this.description,
    required this.date,
    required this.veterinarianId,
    required this.vetName,
    this.treatments = const [],
    this.vaccinations = const [],
    this.instructions,
    this.version,
  });

  final String id;
  final String animalId;
  final String title;
  final String description;
  final String date;
  final String veterinarianId;
  final String vetName;
  final List<CareTreatment> treatments;
  final List<CareVaccination> vaccinations;
  final CareInstructions? instructions;
  final int? version;
}

class CareTreatment {
  const CareTreatment({required this.description, required this.date, this.name});

  final String description;
  final String date;
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is CareTreatment && other.description == description && other.date == date && other.name == name;

  @override
  int get hashCode => Object.hash(description, date, name);
}

class CareVaccination {
  const CareVaccination({required this.name, required this.date, this.observations});

  final String name;
  final String date;
  final String? observations;

  @override
  bool operator ==(Object other) =>
      other is CareVaccination &&
      other.name == name &&
      other.date == date &&
      other.observations == observations;

  @override
  int get hashCode => Object.hash(name, date, observations);
}

class CareInstructions {
  const CareInstructions({required this.content, this.authorName, this.updatedAt});

  final String content;
  final String? authorName;
  final String? updatedAt;
}

class CareItem {
  const CareItem({
    required this.id,
    required this.attentionId,
    required this.content,
    required this.authorId,
    this.authorName,
    required this.createdAt,
    required this.source,
  });

  final String id;
  final String attentionId;
  final String content;
  final String authorId;
  final String? authorName;
  final String createdAt;
  final CareItemSource source;
}

const int maxCareItems = 50;

abstract final class ClinicalTextLimits {
  static const int short = 150;
  static const int attentionDescription = 2000;
  static const int treatmentDescription = 1000;
  static const int vaccinationNotes = 4000;
  static const int careContent = 4000;

  static bool acceptsEdit(String previous, String proposed, int max) =>
      proposed.length <= max || proposed.length < previous.length;
}

class ClinicalDraft {
  const ClinicalDraft({
    this.treatments = const [],
    this.vaccinations = const [],
    this.careItems = const [],
  });

  final List<CareTreatment> treatments;
  final List<CareVaccination> vaccinations;
  final List<String> careItems;

  bool get isEmpty => treatments.isEmpty && vaccinations.isEmpty && careItems.isEmpty;
}

String clinicalDateLimit({DateTime? now}) {
  final current = now ?? DateTime.now();
  return CivilDates.of(current.toUtc());
}

enum CareDateIssue { required, invalid, future }

CareDateIssue? careDateIssue(String date, String maxDate) {
  if (date.trim().isEmpty) return CareDateIssue.required;
  if (!CivilDates.valid(date)) return CareDateIssue.invalid;
  if (date.compareTo(maxDate) > 0) return CareDateIssue.future;
  return null;
}

enum CareTitleIssue { required, tooLong }

CareTitleIssue? careTitleIssue(String title) {
  if (title.trim().isEmpty) return CareTitleIssue.required;
  if (title.length > ClinicalTextLimits.short) return CareTitleIssue.tooLong;
  return null;
}

bool componentDateValid(String date, String today) => careDateIssue(date, today) == null;

bool careItemValid(String content) =>
    content.trim().isNotEmpty && content.length <= ClinicalTextLimits.careContent;

bool treatmentValid(CareTreatment treatment, String today) =>
    (treatment.name?.trim().isNotEmpty ?? false) &&
    treatment.name!.length <= ClinicalTextLimits.short &&
    treatment.description.trim().isNotEmpty &&
    treatment.description.length <= ClinicalTextLimits.treatmentDescription &&
    componentDateValid(treatment.date, today);

bool vaccinationValid(CareVaccination vaccination, String today) =>
    vaccination.name.trim().isNotEmpty &&
    vaccination.name.length <= ClinicalTextLimits.short &&
    (vaccination.observations?.length ?? 0) <= ClinicalTextLimits.vaccinationNotes &&
    componentDateValid(vaccination.date, today);

bool draftValid(ClinicalDraft draft, {String? today}) {
  final max = today ?? clinicalDateLimit();
  return draft.treatments.every((t) => treatmentValid(t, max)) &&
      draft.vaccinations.every((v) => vaccinationValid(v, max)) &&
      draft.careItems.length <= maxCareItems &&
      draft.careItems.every(careItemValid);
}

class NewBasicCare {
  const NewBasicCare({
    required this.animalId,
    required this.title,
    required this.description,
    required this.date,
    this.draft = const ClinicalDraft(),
    this.visitId,
  });

  final String animalId;
  final String title;
  final String description;
  final String date;
  final ClinicalDraft draft;
  final String? visitId;
}

bool careInputValid(NewBasicCare input, {String? today}) {
  final max = today ?? clinicalDateLimit();
  return isUuid(input.animalId) &&
      careTitleIssue(input.title) == null &&
      input.description.trim().isNotEmpty &&
      input.description.length <= ClinicalTextLimits.attentionDescription &&
      careDateIssue(input.date, max) == null;
}

List<CareSummary> sortCareSummaries(Iterable<CareSummary> items) {
  final list = items.toList()
    ..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });
  return list;
}

Set<String> animalInputErrors(NewAnimal input, {String? today}) {
  final errors = <String>{};
  final maxDate = today ?? CivilDates.today();
  if (!isUuid(input.farmId)) errors.add('farmId');
  if (!isUuid(input.speciesId)) errors.add('speciesId');
  final code = input.code?.trim();
  if (code != null && code.isNotEmpty) {
    if (!RegExp(r'^(?=.*[A-Za-z0-9])[A-Za-z0-9-]{1,30}$').hasMatch(code)) errors.add('code');
  }
  if ((input.name?.length ?? 0) > 100) errors.add('name');
  if ((input.breed?.length ?? 0) > 100) errors.add('breed');
  final birth = input.birthDate;
  if (birth != null) {
    if (!CivilDates.valid(birth) || birth.compareTo(maxDate) > 0) errors.add('birthDate');
  }
  return errors;
}

Set<String> animalEditErrors(AnimalDetail base, AnimalEdit input) {
  final errors = animalInputErrors(NewAnimal(
    farmId: base.farmId,
    speciesId: input.speciesId,
    sex: input.sex,
    code: input.code,
    name: input.name,
    breed: input.breed,
    birthDate: input.birthDate,
    photoUrl: input.photoUrl,
  ));
  if (input.code.trim().isEmpty) errors.add('code');
  if (input.version < 0 || input.version != base.version) errors.add('version');
  return errors;
}

class AnimalDeactivation {
  const AnimalDeactivation(this.id, this.status);

  final String id;
  final AnimalStatus status;
}

abstract class LivestockRepository {
  Future<List<AnimalObservation>> observations(String id) =>
      throw AuthFailure(AuthProblem.server);
  Future<AnimalObservation> addObservation(String id, String text) =>
      throw AuthFailure(AuthProblem.server);
  Future<AnimalSummary> updateAnimal(String id, AnimalEdit input) =>
      throw AuthFailure(AuthProblem.server);
  Future<AnimalDeactivation> deactivateAnimal(String id) => throw AuthFailure(AuthProblem.server);
  Future<AnimalSummary> createAnimal(NewAnimal input) => throw AuthFailure(AuthProblem.server);
  Future<AnimalDetail> animal(String id) => throw AuthFailure(AuthProblem.server);
  Future<List<Farm>> farms();
  Future<Farm> farm(String id);
  Future<Farm> createFarm(String name, String? location);
  Future<List<Species>> species();
  Future<Inventory> inventory(InventoryFilter filter);
  Future<Capacity> capacity();
}
