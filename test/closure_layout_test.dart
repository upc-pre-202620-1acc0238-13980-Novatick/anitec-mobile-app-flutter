import 'package:anitec_mobile_app_flutter/features/linking/presentation/linking_screens.dart';
import 'package:anitec_mobile_app_flutter/features/livestock/presentation/animal_screens.dart';
import 'package:anitec_mobile_app_flutter/l10n/app_localizations.dart';
import 'package:anitec_mobile_app_flutter/ui/components/shapes.dart';
import 'package:anitec_mobile_app_flutter/features/livestock/domain/livestock_repository.dart';
import 'package:anitec_mobile_app_flutter/features/livestock/presentation/livestock_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('English fallback keeps Spanish for es-419 and English for en-US', () {
    const supported = AppLocalizations.supportedLocales;
    expect(basicLocaleListResolution(null, supported).languageCode, 'en');
    expect(
      basicLocaleListResolution([
        const Locale('fr', 'CA'),
      ], supported).languageCode,
      'en',
    );
    expect(
      basicLocaleListResolution([
        const Locale('en', 'US'),
      ], supported).languageCode,
      'en',
    );
    expect(
      basicLocaleListResolution([
        const Locale('es', '419'),
      ], supported).languageCode,
      'es',
    );
  });

  testWidgets(
    'animal heading stays fixed above the scrolling content and safe bottom',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(800, 600),
              padding: EdgeInsets.only(top: 25, bottom: 27),
              textScaler: TextScaler.linear(1.45),
            ),
            child: AnimalPage(
              title: 'Observaciones',
              pinnedHeader: true,
              onBack: () {},
              children: const [SizedBox(height: 700), Text('Último elemento')],
            ),
          ),
        ),
      );
      final heading = find.byKey(const ValueKey('animal_header'));
      final top = tester.getTopLeft(heading);
      expect(tester.getSize(heading).height, greaterThanOrEqualTo(62));
      expect(tester.getSize(find.byType(CattleHeaderBand)).height, 55);
      final scroll = find.byType(SingleChildScrollView);
      expect(tester.getRect(scroll).bottom, 573);
      await tester.ensureVisible(find.text('Último elemento'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(heading), top);
      expect(
        tester.getRect(find.text('Último elemento')).bottom,
        lessThan(573),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'linked account card lays out long names and keeps its action reachable',
    (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 260,
                child: LinkCard(
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Nombre largo del perfil veterinario vinculado',
                        ),
                      ),
                      TextButton(
                        onPressed: () => tapped = true,
                        child: const Text('Quitar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Quitar'));
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('registration completes once after build', (tester) async {
    final vm = LivestockViewModel(_UnusedLivestockRepository());
    addTearDown(vm.dispose);
    final created = ValueNotifier<AnimalSummary?>(null);
    addTearDown(created.dispose);
    var completions = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: created,
            builder: (_, animal, _) => AnimalRegistrationScreen(
              state: LivestockState(createdAnimal: animal),
              vm: vm,
              onBack: () {},
              onCreated: (id) {
                expect(
                  SchedulerBinding.instance.schedulerPhase,
                  SchedulerPhase.postFrameCallbacks,
                );
                expect(id, 'qa-animal');
                completions++;
              },
            ),
          ),
        ),
      ),
    );
    created.value = const AnimalSummary(
      id: 'qa-animal',
      code: 'QA-01',
      name: 'Ana QA',
      species: 'Bovino',
      speciesId: 'qa-species',
      farmId: 'qa-farm',
      ownerId: 'qa-owner',
      version: 0,
      status: AnimalStatus.ACTIVO,
    );
    await tester.pump();
    await tester.pump();
    expect(completions, 1);
    expect(tester.takeException(), isNull);
  });
}

class _UnusedLivestockRepository implements LivestockRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
