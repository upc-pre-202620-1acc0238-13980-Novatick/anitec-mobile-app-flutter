import 'package:anitec_mobile_app_flutter/features/linking/domain/linking_repository.dart';
import 'package:anitec_mobile_app_flutter/features/livestock/domain/livestock_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  HomeVisit visit({String id = 'v', int time = 1000, String status = 'PROGRAMADA', String? attentionId}) => HomeVisit(
        id: id,
        animal: 'Luna',
        farmer: 'Owner',
        time: time,
        status: status,
        reason: 'Control',
        animalId: 'animal',
        farmerId: 'farmer',
        attentionId: attentionId,
      );

  test('visit status is derived from instant and lifecycle', () {
    expect(displayStatus(visit(time: 1000), 1000), VisitDisplayStatus.overdue);
    expect(displayStatus(visit(time: 1001), 1000), VisitDisplayStatus.scheduled);
    expect(displayStatus(visit(status: 'COMPLETADA'), 1000), VisitDisplayStatus.completed);
    expect(displayStatus(visit(status: 'CANCELADA'), 1000), VisitDisplayStatus.cancelled);
    expect(displayStatus(visit(status: 'OTRO'), 1000), VisitDisplayStatus.unknown);
  });

  test('care registration needs scheduled visit with animal, farmer and no attention', () {
    expect(hasCareRegistrationContext(visit()), isTrue);
    expect(hasCareRegistrationContext(visit(attentionId: 'a')), isFalse);
    expect(hasCareRegistrationContext(visit(status: 'COMPLETADA')), isFalse);
  });

  test('vet email is bounded and well formed', () {
    expect(validVetEmail('vet@example.com'), isTrue);
    expect(validVetEmail(' vet@example.com '), isTrue);
    expect(validVetEmail('vet@example'), isFalse);
    expect(validVetEmail('${'a' * 140}@example.com'), isFalse);
    expect(validVetEmail(''), isFalse);
  });

  test('linked animals filter by search, species and farm', () {
    const animals = [
      AnimalSummary(
        id: '1',
        code: 'A-001',
        name: 'Luna',
        species: 'Bovino',
        speciesId: 's1',
        status: AnimalStatus.ACTIVO,
        farmId: 'f1',
        ownerId: 'o',
        version: 0,
      ),
      AnimalSummary(
        id: '2',
        code: 'B-002',
        name: 'Rayo',
        species: 'Equino',
        speciesId: 's2',
        status: AnimalStatus.ACTIVO,
        farmId: 'f2',
        ownerId: 'o',
        version: 0,
      ),
    ];
    expect(filterLinkedAnimals(animals, search: 'lun').single.id, '1');
    expect(filterLinkedAnimals(animals, speciesId: 's2').single.id, '2');
    expect(filterLinkedAnimals(animals, farmId: 'f1').single.id, '1');
    expect(filterLinkedAnimals(animals, search: 'zzz'), isEmpty);
  });

  test('care summaries sort by date descending then id', () {
    final items = sortCareSummaries(const [
      CareSummary(id: 'b', title: 'b', vetName: 'v', date: '2026-01-01', summary: 's'),
      CareSummary(id: 'a', title: 'a', vetName: 'v', date: '2026-02-01', summary: 's'),
      CareSummary(id: 'c', title: 'c', vetName: 'v', date: '2026-02-01', summary: 's'),
    ]);
    expect(items.map((item) => item.id).toList(), ['a', 'c', 'b']);
  });

  test('care inputs enforce title, description and clinical draft', () {
    const valid = NewBasicCare(animalId: '22222222-2222-4222-8222-222222222222', title: 'Control', description: 'Detalle', date: '2026-01-01');
    expect(careInputValid(valid, today: '2026-01-31'), isTrue);
    expect(careInputValid(const NewBasicCare(animalId: '22222222-2222-4222-8222-222222222222', title: ' ', description: 'x', date: '2026-01-01'), today: '2026-01-31'), isFalse);
    expect(careInputValid(valid, today: '2025-12-31'), isFalse);
    expect(
      draftValid(
        const ClinicalDraft(treatments: [CareTreatment(name: '', description: 'x', date: '2026-01-01')]),
        today: '2026-01-31',
      ),
      isFalse,
    );
  });
}
