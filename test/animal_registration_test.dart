import 'package:anitec_mobile_app_flutter/features/livestock/domain/livestock_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const farm = '22222222-2222-4222-8222-222222222222';
  const species = '33333333-3333-4333-8333-333333333333';

  test('optional code and unknown sex are valid and limits are contractual', () {
    final input = NewAnimal(
      farmId: farm,
      speciesId: species,
      sex: AnimalSex.DESCONOCIDO,
      name: 'a' * 100,
      breed: 'b' * 100,
    );
    expect(animalInputErrors(input), isEmpty);
    expect(
      animalInputErrors(NewAnimal(
        farmId: farm,
        speciesId: species,
        sex: AnimalSex.DESCONOCIDO,
        name: 'a' * 101,
        breed: 'b' * 101,
      )),
      {'name', 'breed'},
    );
    expect(input.copy(code: '---'), isNotNull);
  });

  test('code contract rejects punctuation and accepts Z-001', () {
    expect(animalInputErrors(const NewAnimal(farmId: farm, speciesId: species, sex: AnimalSex.DESCONOCIDO, code: '---')), {'code'});
    expect(animalInputErrors(const NewAnimal(farmId: farm, speciesId: species, sex: AnimalSex.DESCONOCIDO, code: 'á')), {'code'});
    expect(animalInputErrors(const NewAnimal(farmId: farm, speciesId: species, sex: AnimalSex.DESCONOCIDO, code: 'Z-001')), isEmpty);
    expect(animalInputErrors(const NewAnimal(farmId: farm, speciesId: species, sex: AnimalSex.DESCONOCIDO, code: ' ')), isEmpty);
  });

  test('civil dates reject malformed, impossible and future dates', () {
    for (final date in ['2025-02-29', '2024-13-01', '01/01/2020', '2024-03-02']) {
      expect(
        animalInputErrors(
          NewAnimal(farmId: farm, speciesId: species, sex: AnimalSex.HEMBRA, birthDate: date),
          today: '2024-03-01',
        ),
        contains('birthDate'),
        reason: date,
      );
    }
    expect(
      animalInputErrors(
        const NewAnimal(farmId: farm, speciesId: species, sex: AnimalSex.HEMBRA, birthDate: '2024-02-29'),
        today: '2024-03-01',
      ),
      isEmpty,
    );
  });
}

extension on NewAnimal {
  NewAnimal copy({String? code}) => NewAnimal(
        farmId: farmId,
        speciesId: speciesId,
        sex: sex,
        code: code ?? this.code,
        name: name,
        breed: breed,
        birthDate: birthDate,
        photoUrl: photoUrl,
      );
}
