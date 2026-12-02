import '../../../core/date_utils.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/domain/livestock_repository.dart';

class HomeVisit {
  const HomeVisit({
    required this.id,
    required this.animal,
    required this.farmer,
    required this.time,
    required this.status,
    required this.reason,
    this.animalId,
    this.farmerId,
    this.type = 'VISITA',
    this.attentionId,
  });

  final String id;
  final String? animal;
  final String farmer;
  final int time;
  final String status;
  final String? reason;
  final String? animalId;
  final String? farmerId;
  final String type;
  final String? attentionId;
}

class FarmerVisit {
  const FarmerVisit({required this.visit, required this.animalCode, required this.vetName});

  final HomeVisit visit;
  final String animalCode;
  final String vetName;
}

enum VisitDisplayStatus { scheduled, completed, overdue, cancelled, unknown }

VisitDisplayStatus displayStatus(HomeVisit visit, int now) {
  switch (visit.status) {
    case 'PROGRAMADA':
      return visit.time <= now ? VisitDisplayStatus.overdue : VisitDisplayStatus.scheduled;
    case 'COMPLETADA':
      return VisitDisplayStatus.completed;
    case 'CANCELADA':
      return VisitDisplayStatus.cancelled;
    default:
      return VisitDisplayStatus.unknown;
  }
}

bool hasCareRegistrationContext(HomeVisit visit) =>
    visit.status == 'PROGRAMADA' &&
    visit.animalId != null &&
    visit.farmerId != null &&
    visit.attentionId == null;

/// Home-only read window: civil day in the device zone, UTC bounds on the wire.
class VisitDay {
  const VisitDay(this.start, this.end);

  final int start;
  final int end;

  bool contains(int millis) => millis >= start && millis < end;

  String utc(int millis) => Instants.wire(millis);

  factory VisitDay.current({int? now, DateTime? zone}) {
    final current = zone ?? DateTime.now();
    final base = now == null ? current : DateTime.fromMillisecondsSinceEpoch(now);
    final start = DateTime(base.year, base.month, base.day);
    return VisitDay(start.millisecondsSinceEpoch, DateTime(base.year, base.month, base.day + 1).millisecondsSinceEpoch);
  }
}

int? visitLocalMillis(String date, String time) {
  final parsed = Instants.local(date, time);
  return parsed?.millisecondsSinceEpoch;
}

bool visitInputValid({
  required String? owner,
  required String? animal,
  required String reason,
  required String date,
  required String time,
  int? now,
  DateTime? zone,
}) {
  final current = now ?? DateTime.now().millisecondsSinceEpoch;
  final millis = visitLocalMillis(date, time);
  return owner != null &&
      owner.trim().isNotEmpty &&
      animal != null &&
      animal.trim().isNotEmpty &&
      reason.trim().isNotEmpty &&
      reason.length <= 255 &&
      (millis ?? -9223372036854775808) > current;
}

class Invitation {
  const Invitation({
    required this.id,
    required this.email,
    required this.status,
    required this.delivery,
    required this.sentAt,
  });

  final String id;
  final String email;
  final String status;
  final String delivery;
  final String sentAt;
}

class PendingInvitation {
  const PendingInvitation({required this.id, required this.farmerName, required this.sentDate});

  final String id;
  final String farmerName;
  final String sentDate;
}

class VetLink {
  const VetLink({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.vetId,
    required this.vetName,
    required this.linkedAt,
  });

  final String id;
  final String farmerId;
  final String farmerName;
  final String vetId;
  final String vetName;
  final String linkedAt;
}

class LinkedFarm {
  const LinkedFarm({required this.id, required this.name, required this.animals});

  final String id;
  final String name;
  final int animals;
}

class LinkedFarmer {
  const LinkedFarmer({
    required this.id,
    required this.name,
    required this.animals,
    required this.farms,
  });

  final String id;
  final String name;
  final int animals;
  final List<LinkedFarm> farms;
}

class LinkCapacity {
  const LinkCapacity({required this.vetId, required this.allowed, required this.active, required this.revision});

  final String vetId;
  final int allowed;
  final int active;
  final int revision;
}

class RecentCare {
  const RecentCare({required this.animalId, required this.animalName, required this.summary});

  final String animalId;
  final String? animalName;
  final CareSummary summary;
}

class RecentCarePage {
  const RecentCarePage({required this.entries, required this.hasNext});

  final List<RecentCare> entries;
  final bool hasNext;
}

List<AnimalSummary> filterLinkedAnimals(
  List<AnimalSummary> animals, {
  String search = '',
  String? speciesId,
  String? farmId,
}) {
  final query = search.toLowerCase();
  return animals
      .where((animal) =>
          (farmId == null || animal.farmId == farmId) &&
          (speciesId == null || animal.speciesId == speciesId) &&
          (animal.code.toLowerCase().contains(query) ||
              (animal.name ?? '').toLowerCase().contains(query)))
      .toList();
}

bool validVetEmail(String value) {
  final trimmed = value.trim();
  return trimmed.length <= 150 && RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(trimmed);
}

abstract class LinkingRepository {
  bool get recentCareEnabled => false;

  Future<RecentCarePage> recentCare(int page, int size) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  bool get clinicalWritesEnabled => false;

  Future<BasicCare> editCare(BasicCare original, NewBasicCare input) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<List<CareItem>> careItems(String attentionId) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<CareItem> addCareItem(String attentionId, String animalId, String content) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<void> addTreatment(BasicCare care, CareTreatment treatment) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<void> addVaccination(BasicCare care, CareVaccination vaccination) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<void> saveInstructions(BasicCare care, String content) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<void> scheduleFollowUp(BasicCare care, int scheduledAt, String reason) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);
  Future<List<CareSummary>> medicalHistory(String animalId) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<BasicCare> createCare(String farmerId, NewBasicCare input) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<BasicCare> care(String id, String animalId) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<List<FarmerVisit>> upcomingVisits() => throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<String> scheduleVisit(String farmerId, String animalId, String scheduledAt, String reason) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<HomeVisit> rescheduleVisit(HomeVisit visit, int scheduledAt) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<List<HomeVisit>> todayVisits(VisitDay day) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<List<AnimalObservation>> observations(String farmerId, String animalId) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<List<Farm>> farms(String farmerId) => throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<Inventory> animals(String farmerId) => throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<AnimalDetail> animal(String farmerId, String animalId) =>
      throw AuthFailure(AuthProblem.forbidden, status: 403);

  Future<List<VetLink>> links();

  Future<Invitation> invite(String email, String language);

  Future<List<PendingInvitation>> pending();

  Future<Invitation> respond(String id, bool accept);

  Future<List<LinkedFarmer>> farmers();

  Future<LinkCapacity> capacity();

  Future<void> revoke(String id);
}
