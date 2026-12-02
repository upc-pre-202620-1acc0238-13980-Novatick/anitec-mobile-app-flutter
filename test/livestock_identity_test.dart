import 'package:anitec_mobile_app_flutter/features/livestock/presentation/livestock_visuals.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('official species have distinct icons and unknown names stay neutral', () {
    final names = ['Bovino', 'Ovino', 'Caprino', 'Porcino', 'Equino'];
    final icons = names.map(livestockSpeciesIcon).toList();
    expect(icons.toSet().length, 5);
    expect(icons.contains('ic_folder'), isFalse);
    expect(livestockSpeciesIcon(' BOVINO '), icons.first);
    for (final name in ['', 'Bovino desconocido', 'Mixto', 'Avícola']) {
      expect(livestockSpeciesIcon(name), 'ic_folder');
    }
  });

  test('initials come from the current user including unicode and missing names', () {
    expect(livestockInitials('Alex', 'Rivera'), 'AR');
    expect(livestockInitials(' Érika ', ' Ñahui '), 'ÉÑ');
    expect(livestockInitials('Alex', ''), 'A');
    expect(livestockInitials(' ', ''), '?');
  });
}
