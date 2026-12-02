import 'package:anitec_mobile_app_flutter/features/auth/domain/auth_repository.dart';
import 'package:anitec_mobile_app_flutter/features/linking/domain/linking_repository.dart';
import 'package:anitec_mobile_app_flutter/features/linking/presentation/linking_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLinking extends LinkingRepository {
  FakeLinking({this.role = Role.VETERINARIO});

  final Role role;
  List<HomeVisit> today = const [];
  List<FarmerVisit> upcoming = const [];
  List<VetLink> linkItems = const [];
  List<LinkedFarmer> farmerItems = const [];
  AuthFailure? todayError;
  AuthFailure? linksError;
  int todayReads = 0;

  @override
  Future<List<HomeVisit>> todayVisits(VisitDay day) async {
    todayReads++;
    if (todayError != null) throw todayError!;
    return today.where((visit) => day.contains(visit.time)).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
  }

  @override
  Future<List<FarmerVisit>> upcomingVisits() async => upcoming;

  @override
  Future<List<VetLink>> links() async {
    if (linksError != null) throw linksError!;
    return linkItems;
  }

  @override
  Future<List<LinkedFarmer>> farmers() async => farmerItems;

  @override
  Future<LinkCapacity> capacity() async => const LinkCapacity(vetId: 'vet', allowed: 3, active: 1, revision: 0);

  @override
  Future<List<PendingInvitation>> pending() async => const [];

  @override
  Future<Invitation> invite(String email, String language) async =>
      throw AuthFailure(AuthProblem.server);

  @override
  Future<Invitation> respond(String id, bool accept) async => throw AuthFailure(AuthProblem.server);

  @override
  Future<void> revoke(String id) async {}
}

HomeVisit visit(String id, int time, {String status = 'PROGRAMADA'}) => HomeVisit(
      id: id,
      animal: 'Luna',
      farmer: 'Owner',
      time: time,
      status: status,
      reason: 'Control',
      animalId: 'animal',
      farmerId: 'farmer',
    );

void main() {
  test('farmer visits drop non-scheduled and past visits and sort by time', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final repo = FakeLinking(role: Role.GANADERO)
      ..upcoming = [
        FarmerVisit(visit: visit('late', now + 20000), animalCode: 'A', vetName: 'Vet'),
        FarmerVisit(visit: visit('past', now - 20000), animalCode: 'A', vetName: 'Vet'),
        FarmerVisit(visit: visit('cancelled', now + 30000, status: 'CANCELADA'), animalCode: 'A', vetName: 'Vet'),
        FarmerVisit(visit: visit('soon', now + 10000), animalCode: 'A', vetName: 'Vet'),
      ];
    final vm = FarmerVisitsViewModel(repo, Role.GANADERO);
    await vm.load();
    expect(vm.state.items!.map((item) => item.visit.id).toList(), ['soon', 'late']);
    vm.dispose();
  });

  test('farmer visits reject a non-farmer role', () async {
    final vm = FarmerVisitsViewModel(FakeLinking(), Role.VETERINARIO);
    await vm.load();
    expect(vm.state.error!.status, 403);
    vm.dispose();
  });

  test('linking home reads today and surfaces read errors', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final repo = FakeLinking()
      ..today = [visit('a', now - 1000), visit('b', now + 60000)];
    final vm = LinkingViewModel(repo, Role.VETERINARIO);
    await vm.readToday(VisitDay(0, 1 << 62));
    expect(vm.state.today.value, isNotEmpty);
    repo.today = const [];
    repo.todayError = AuthFailure(AuthProblem.network);
    await vm.readToday(VisitDay(0, 1 << 62));
    expect(vm.state.today.error!.problem, AuthProblem.network);
    vm.dispose();
  });

  test('ganadero refresh reads links without vet-only reads', () async {
    final repo = FakeLinking(role: Role.GANADERO);
    final vm = LinkingViewModel(repo, Role.GANADERO);
    await vm.refresh();
    expect(vm.state.links.error, isNull);
    expect(vm.state.links.value, isEmpty);
    expect(vm.state.farmers.loading, isFalse);
    vm.dispose();
  });

  test('links read errors keep the failure visible', () async {
    final repo = FakeLinking(role: Role.GANADERO)..linksError = AuthFailure(AuthProblem.forbidden, status: 403);
    final vm = LinkingViewModel(repo, Role.GANADERO);
    await vm.refresh();
    expect(vm.state.links.error!.status, 403);
    vm.dispose();
  });
}
