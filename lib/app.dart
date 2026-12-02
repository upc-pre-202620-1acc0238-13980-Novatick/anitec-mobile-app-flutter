import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_container.dart';
import 'features/account/presentation/account_screen.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_view_model.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/auth/presentation/registration_view_model.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/auth/presentation/verify_email_screen.dart';
import 'features/auth/presentation/welcome_screen.dart';
import 'features/linking/presentation/care_screens.dart';
import 'features/linking/presentation/care_view_models.dart';
import 'features/linking/presentation/linked_animal_screens.dart';
import 'features/linking/presentation/linking_screens.dart';
import 'features/linking/presentation/linking_view_model.dart';
import 'features/linking/presentation/vet_home_screen.dart';
import 'features/linking/presentation/visit_screens.dart';
import 'features/livestock/presentation/animal_screens.dart';
import 'features/livestock/presentation/livestock_view_model.dart';
import 'features/livestock/presentation/observation_screens.dart';
import 'features/livestock/presentation/rancher_home_screen.dart';
import 'features/livestock/presentation/livestock_visuals.dart';
import 'l10n/app_localizations.dart';
import 'ui/components/svg_icon.dart';
import 'ui/theme/colors.dart';
import 'ui/theme/theme.dart';
import 'ui/theme/typography.dart';

class AnitecApp extends StatefulWidget {
  const AnitecApp({super.key, required this.container});

  final AppContainer container;

  @override
  State<AnitecApp> createState() => _AnitecAppState();
}

class _AnitecAppState extends State<AnitecApp> {
  late final AuthViewModel _authViewModel;
  late final RegistrationViewModel _registration;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authViewModel = AuthViewModel(widget.container.auth);
    _registration = RegistrationViewModel(widget.container.registration);
    _router = GoRouter(
      initialLocation: '/',
      refreshListenable: widget.container.profile,
      redirect: (context, state) {
        final profile = widget.container.profile.value;
        final location = state.matchedLocation;
        final public = location == '/' || location == '/welcome' || location == '/login' || location == '/register';
        if (profile == null) return public ? null : '/welcome';
        if (public && location != '/') return '/home';
        if (location.startsWith('/rancher/') && profile.role != Role.GANADERO ||
            location.startsWith('/vet/') && profile.role != Role.VETERINARIO) {
          return '/home';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => SplashScreen(onTimeout: _finishSplash)),
        GoRoute(path: '/welcome', builder: (context, state) => WelcomeScreen(
          onNavigateToLogin: () => context.go('/login'),
          onNavigateToRegister: () => context.go('/register'),
        )),
        GoRoute(path: '/login', builder: (context, state) => const _LoginPage()),
        GoRoute(path: '/register', builder: (context, state) => _RegisterFlow(registration: _registration)),
        GoRoute(path: '/home', builder: (context, state) => const _HomeShell()),
        ..._rancherRoutes(),
        ..._vetRoutes(),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text(state.error?.message ?? 'Not found')),
      ),
    );
  }

  void _finishSplash() {
    if (!mounted) return;
    _router.go(widget.container.profile.value == null ? '/welcome' : '/home');
  }

  @override
  void dispose() {
    _router.dispose();
    _authViewModel.dispose();
    _registration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Profile?>(
      valueListenable: widget.container.profile,
      builder: (context, profile, _) => _buildProviders(profile),
    );
  }

  Widget _buildProviders(Profile? profile) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authViewModel),
        ChangeNotifierProvider.value(value: _registration),
        Provider<AppContainer>.value(value: widget.container),
        ChangeNotifierProvider(
          key: ValueKey('livestock-${profile?.id}'),
          create: (_) => LivestockViewModel(widget.container.livestock)..start(),
        ),
        ChangeNotifierProvider(
          key: ValueKey('linking-${profile?.id}'),
          create: (_) => LinkingViewModel(widget.container.linking, profile?.role ?? Role.GANADERO)..refresh(),
        ),
        ChangeNotifierProvider(
          key: ValueKey('visits-${profile?.id}'),
          create: (_) => VisitsViewModel(widget.container.linking, profile?.role ?? Role.GANADERO),
        ),
        ChangeNotifierProvider(
          key: ValueKey('farmer-visits-${profile?.id}'),
          create: (_) => FarmerVisitsViewModel(widget.container.linking, profile?.role ?? Role.GANADERO),
        ),
        ChangeNotifierProvider(
          key: ValueKey('care-${profile?.id}'),
          create: (_) => BasicCareViewModel(widget.container.linking, profile?.role ?? Role.GANADERO),
        ),
        ChangeNotifierProvider(
          key: ValueKey('recent-care-${profile?.id}'),
          create: (_) => RecentCareViewModel(widget.container.linking),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: _router,
        theme: buildAniTecTheme(),
        onGenerateTitle: (context) => 'ANITEC',
        locale: null,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => WithGreenStatusBar(
          child: Material(
            color: Colors.white,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

/// Edge-to-edge green status bar with light icons, like `WithGreenStatusBar`.
class WithGreenStatusBar extends StatelessWidget {
  const WithGreenStatusBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: primaryGreenAccent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: child,
      );
}

class _LoginPage extends StatelessWidget {
  const _LoginPage();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final state = auth.uiState;
    return LoginScreen(
      onNavigateToRegister: () => context.go('/register'),
      onLogin: auth.login,
      busy: state.busy,
      problem: state.problem,
      notice: state.notice,
      onRetryRestore: auth.restore,
      onRetryLogout: auth.logout,
      logoutBlocked: state.logoutBlocked,
      retryLogout: state.retryLogout,
      unverified: state.unverified,
      onForgotPasswordClick: () => auth.notice(Notice.recovery),
      onContinueVerification: () => auth.continueVerification((email, password) {
        context.read<RegistrationViewModel>().continueVerification(email, password);
        context.go('/register');
      }),
    );
  }
}

class _RegisterFlow extends StatefulWidget {
  const _RegisterFlow({required this.registration});

  final RegistrationViewModel registration;

  @override
  State<_RegisterFlow> createState() => _RegisterFlowState();
}

class _RegisterFlowState extends State<_RegisterFlow> {
  @override
  void initState() {
    super.initState();
    widget.registration.addListener(_onChange);
  }

  void _onChange() {
    if (!mounted) return;
    if (widget.registration.uiState.step == RegistrationStep.complete) {
      widget.registration.abandon();
      context.read<AuthViewModel>().notice(Notice.verified);
      context.go('/login');
    }
  }

  @override
  void dispose() {
    widget.registration.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RegistrationViewModel>().uiState;
    if (state.step == RegistrationStep.verify) {
      return VerifyEmailScreen(
        state: state,
        onVerify: widget.registration.verify,
        onChangeEmailClick: () {
          widget.registration.abandon(changingEmail: true);
          context.go('/register');
        },
        onResend: (credential) => widget.registration.resend(
          credential,
          Localizations.localeOf(context).languageCode,
        ),
        onLogin: () {
          widget.registration.abandon();
          context.go('/login');
        },
        passwordDraft: widget.registration.passwordDraftForEntry,
        onPasswordChange: widget.registration.updatePasswordDraft,
        onDismissPassword: widget.registration.dismissPasswordPrompt,
      );
    }
    return RegisterScreen(
      onSubmit: (form) => widget.registration.register(form, Localizations.localeOf(context).languageCode),
      state: state,
      onNavigateToLogin: () {
        widget.registration.abandon();
        context.go('/login');
      },
    );
  }
}

class _HomeShell extends StatelessWidget {
  const _HomeShell();

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AppContainer>().profile.value;
    if (profile == null) return const SizedBox.shrink();
    return profile.role == Role.VETERINARIO ? const _VetTabs() : const _RancherTabs();
  }
}

class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold({
    required this.index,
    required this.onSelect,
    required this.children,
    required this.labels,
    required this.icons,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<Widget> children;
  final List<String> labels;
  final List<String> icons;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(top: false, child: IndexedStack(index: index, children: children)),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE5ECE8))),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 62,
              child: Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelect(i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgIcon(
                              icons[i],
                              size: 22,
                              color: i == index ? primaryGreen : neutralSlate,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              labels[i],
                              style: poppinsStyle(
                                fontSize: 9,
                                fontWeight: i == index ? FontWeight.w600 : FontWeight.w500,
                                color: i == index ? primaryGreen : neutralSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _RancherTabs extends StatefulWidget {
  const _RancherTabs();

  @override
  State<_RancherTabs> createState() => _RancherTabsState();
}

class _RancherTabsState extends State<_RancherTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profile = context.read<AppContainer>().profile.value!;
    final livestock = context.watch<LivestockViewModel>();
    final vm = context.read<LivestockViewModel>();
    return _ShellScaffold(
      index: _index,
      onSelect: (value) => setState(() => _index = value),
      labels: [l.ls_tab_home, l.ls_tab_cattle, l.ls_tab_vets, l.ls_tab_profile],
      icons: const ['ic_home', 'ic_cow', 'ic_users', 'ic_user'],
      children: [
        RancherHomeScreen(
          profileName: profile.name,
          profileInitials: livestockInitials(profile.name, profile.lastName),
          children: [
            LivestockHomeSummary(
              value: livestock.uiState.capacity,
              onInventory: () => setState(() => _index = 1),
              onRetry: vm.refreshFoundation,
              onRegister: () => context.push('/rancher/new-animal'),
              onInvite: () => context.push('/rancher/invite'),
              visitsContent: FarmerUpcomingHome(
                onAll: () => context.push('/rancher/visits'),
                onSelect: (visit) => context.push('/rancher/visit/${visit.visit.id}'),
              ),
              recentContent: _RecentCareHome(
                onAll: () => context.push('/rancher/recent-care'),
              ),
            ),
          ],
        ),
        LivestockInventoryScreen(
          state: livestock.uiState,
          vm: vm,
          onRegister: () => context.push('/rancher/new-animal'),
          onAnimal: (id) => context.push('/rancher/animal/$id'),
        ),
        RancherLinksScreen(onInvite: () => context.push('/rancher/invite')),
        AccountScreen(
          name: '${profile.name} ${profile.lastName}'.trim(),
          email: profile.email,
          role: profile.role,
          onLogout: context.read<AuthViewModel>().logout,
        ),
      ],
    );
  }
}

class _RecentCareHome extends StatefulWidget {
  const _RecentCareHome({required this.onAll});

  final VoidCallback onAll;

  @override
  State<_RecentCareHome> createState() => _RecentCareHomeState();
}

class _RecentCareHomeState extends State<_RecentCareHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<RecentCareViewModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<RecentCareViewModel>();
    final state = vm.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: LsText(l.ls_recent_indications, bold: true)),
            TextButton(
              onPressed: state.enabled ? widget.onAll : null,
              child: LsText(l.care_view_all, size: 11, bold: true, color: primaryGreen),
            ),
          ],
        ),
        if (state.error != null) LsNotice(l.care_unavailable),
        if (!state.enabled) LsNotice(l.care_unavailable),
        if (state.enabled && state.entries.isEmpty && !state.loading) LsNotice(l.clinical_recent_empty),
        for (final entry in state.entries.take(2))
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: LivestockVisuals.pale,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LsText(entry.animalName ?? l.care_animal, size: 11, bold: true),
                      LsText(
                        l.care_byline(entry.summary.date, entry.summary.vetName),
                        size: 9,
                        color: neutralSlate,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _VetTabs extends StatefulWidget {
  const _VetTabs();

  @override
  State<_VetTabs> createState() => _VetTabsState();
}

class _VetTabsState extends State<_VetTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profile = context.read<AppContainer>().profile.value!;
    return _ShellScaffold(
      index: _index,
      onSelect: (value) => setState(() => _index = value),
      labels: [l.lk_home, l.lk_agenda, l.lk_farmers, l.lk_profile],
      icons: const ['ic_home', 'link_calendar_official', 'ic_users', 'ic_user'],
      children: [
        VeterinaryHome(
          profileName: profile.name,
          profileInitials: livestockInitials(profile.name, profile.lastName),
          onFarmers: () => setState(() => _index = 2),
          onInvitations: () => context.push('/vet/invitations'),
          onAccount: () => setState(() => _index = 3),
          onSchedule: () => context.push('/vet/agenda/new'),
          onAgenda: () => setState(() => _index = 1),
          onVisit: (visit) => context.push('/vet/visit/${visit.id}?at=${visit.time}'),
        ),
        VisitsAgendaScreen(
          onSchedule: () => context.push('/vet/agenda/new'),
          onVisit: (visit) => context.push('/vet/visit/${visit.id}?at=${visit.time}'),
        ),
        VeterinarianFarmersScreen(
          onDetail: (id) => context.push('/vet/rancher/$id'),
          onInvitations: () => context.push('/vet/invitations'),
        ),
        AccountScreen(
          name: '${profile.name} ${profile.lastName}'.trim(),
          email: profile.email,
          role: profile.role,
          onLogout: context.read<AuthViewModel>().logout,
        ),
      ],
    );
  }
}

String _vetName(BuildContext context) {
  final profile = context.read<AppContainer>().profile.value;
  return profile?.name ?? '';
}

List<GoRoute> _rancherRoutes() => [
      GoRoute(
        path: '/rancher/new-animal',
        builder: (context, state) {
          final vm = context.read<LivestockViewModel>();
          return AnimalRegistrationScreen(
            state: context.watch<LivestockViewModel>().uiState,
            vm: vm,
            onBack: context.pop,
            onCreated: (id) {
              vm.consumeAnimal();
              context.pushReplacement('/rancher/animal/$id');
            },
          );
        },
      ),
      GoRoute(
        path: '/rancher/animal/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return _RancherAnimalDetail(id: id);
        },
      ),
      GoRoute(
        path: '/rancher/animal/:id/edit',
        builder: (context, state) {
          final vm = context.read<LivestockViewModel>();
          return AnimalEditScreen(
            state: context.watch<LivestockViewModel>().uiState,
            vm: vm,
            onBack: context.pop,
            onSaved: () {
              vm.consumeMutation();
              context.pop();
            },
          );
        },
      ),
      GoRoute(
        path: '/rancher/animal/:id/observations',
        builder: (context, state) => _RancherObservations(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/rancher/animal/:id/observation/new',
        builder: (context, state) => _RancherObservationForm(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/rancher/invite',
        builder: (context, state) => InviteVetScreen(onBack: context.pop),
      ),
      GoRoute(
        path: '/rancher/visits',
        builder: (context, state) => FarmerUpcomingScreen(
          onBack: context.pop,
          onSelect: (visit) => context.push('/rancher/visit/${visit.visit.id}'),
        ),
      ),
      GoRoute(
        path: '/rancher/visit/:id',
        builder: (context, state) => FarmerVisitDetailScreen(
          id: state.pathParameters['id']!,
          onBack: context.pop,
        ),
      ),
      GoRoute(
        path: '/rancher/recent-care',
        builder: (context, state) => RecentCareScreen(
          onBack: context.pop,
          onAnimal: (entry) => context.push('/rancher/care/${entry.animalId}/${entry.summary.id}'),
        ),
      ),
      GoRoute(
        path: '/rancher/care/:animal/:id',
        builder: (context, state) => CareDetailScreen(
          farmerId: context.read<AppContainer>().profile.value?.id ?? '',
          careId: state.pathParameters['id']!,
          animalId: state.pathParameters['animal']!,
          onBack: context.pop,
        ),
      ),
    ];

List<GoRoute> _vetRoutes() => [
      GoRoute(
        path: '/vet/agenda/new',
        builder: (context, state) => VisitScheduleScreen(
          onBack: context.pop,
          onConfirmed: context.pop,
        ),
      ),
      GoRoute(
        path: '/vet/visit/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final at = int.tryParse(state.uri.queryParameters['at'] ?? '') ??
              DateTime.now().millisecondsSinceEpoch;
          return VisitDetailScreen(
            id: id,
            at: at,
            vetName: _vetName(context),
            onBack: context.pop,
            onRegisterCare: (visit) => context.push(
              '/vet/rancher/${visit.farmerId}/animals/${visit.animalId}/care-new?visit=${visit.id}',
            ),
            onRescheduled: (_) => context.pop(),
          );
        },
      ),
      GoRoute(
        path: '/vet/invitations',
        builder: (context, state) => VeterinarianInvitationsScreen(onBack: context.pop),
      ),
      GoRoute(
        path: '/vet/rancher/:id',
        builder: (context, state) => LinkedFarmerDetailScreen(
          id: state.pathParameters['id']!,
          onBack: context.pop,
          onAnimals: () => context.push('/vet/rancher/${state.pathParameters['id']}/animals'),
        ),
      ),
      GoRoute(
        path: '/vet/rancher/:id/animals',
        builder: (context, state) => LinkedAnimalsScreen(
          farmerId: state.pathParameters['id']!,
          onBack: context.pop,
          onAnimal: (animal) => context.push('/vet/rancher/${state.pathParameters['id']}/animals/$animal'),
        ),
      ),
      GoRoute(
        path: '/vet/rancher/:farmer/animals/:animal',
        builder: (context, state) {
          final farmer = state.pathParameters['farmer']!;
          final animal = state.pathParameters['animal']!;
          return LinkedAnimalDetailScreen(
            farmerId: farmer,
            animalId: animal,
            onBack: context.pop,
            onAllObservations: () => context.push('/vet/rancher/$farmer/animals/$animal/observations'),
            onHistory: () => context.push('/vet/rancher/$farmer/animals/$animal/care-history'),
            onCare: (careId) => context.push('/vet/rancher/$farmer/animals/$animal/care/$careId'),
            onSchedule: () {
              context.push('/vet/agenda/new');
            },
            onRegisterCare: () => context.push('/vet/rancher/$farmer/animals/$animal/care-new'),
          );
        },
      ),
      GoRoute(
        path: '/vet/rancher/:farmer/animals/:animal/observations',
        builder: (context, state) => LinkedObservationsScreen(
          farmerId: state.pathParameters['farmer']!,
          animalId: state.pathParameters['animal']!,
          onBack: context.pop,
        ),
      ),
      GoRoute(
        path: '/vet/rancher/:farmer/animals/:animal/care-history',
        builder: (context, state) {
          final farmer = state.pathParameters['farmer']!;
          final animal = state.pathParameters['animal']!;
          return CareHistoryScreen(
            farmerId: farmer,
            animalId: animal,
            onBack: context.pop,
            onCreate: () => context.push('/vet/rancher/$farmer/animals/$animal/care-new'),
            onCare: (careId) => context.push('/vet/rancher/$farmer/animals/$animal/care/$careId'),
          );
        },
      ),
      GoRoute(
        path: '/vet/rancher/:farmer/animals/:animal/care/:careId',
        builder: (context, state) {
          final farmer = state.pathParameters['farmer']!;
          final animal = state.pathParameters['animal']!;
          return CareDetailScreen(
            farmerId: farmer,
            animalId: animal,
            careId: state.pathParameters['careId']!,
            onBack: context.pop,
            onHistory: () => context.push('/vet/rancher/$farmer/animals/$animal/care-history'),
            onEdit: (care) => context.push('/vet/rancher/$farmer/animals/$animal/care-edit/${care.id}'),
          );
        },
      ),
      GoRoute(
        path: '/vet/rancher/:farmer/animals/:animal/care-new',
        builder: (context, state) {
          final farmer = state.pathParameters['farmer']!;
          final animal = state.pathParameters['animal']!;
          final visit = state.uri.queryParameters['visit'];
          return CareFormScreen(
            farmerId: farmer,
            animalId: animal,
            visitId: visit,
            onBack: context.pop,
            onSaved: (care) => context.pushReplacement(
              '/vet/rancher/$farmer/animals/$animal/care/${care.id}',
            ),
          );
        },
      ),
      GoRoute(
        path: '/vet/rancher/:farmer/animals/:animal/care-edit/:careId',
        builder: (context, state) {
          final farmer = state.pathParameters['farmer']!;
          final animal = state.pathParameters['animal']!;
          final careId = state.pathParameters['careId']!;
          return _CareEditRoute(farmer: farmer, animal: animal, careId: careId);
        },
      ),
    ];

class _CareEditRoute extends StatefulWidget {
  const _CareEditRoute({required this.farmer, required this.animal, required this.careId});

  final String farmer;
  final String animal;
  final String careId;

  @override
  State<_CareEditRoute> createState() => _CareEditRouteState();
}

class _CareEditRouteState extends State<_CareEditRoute> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<BasicCareViewModel>().openCare(widget.careId, widget.animal),
    );
  }

  @override
  Widget build(BuildContext context) {
    final care = context.watch<BasicCareViewModel>().state.detail.value;
    if (care == null || care.id != widget.careId) {
      return Scaffold(body: Center(child: Text(AppLocalizations.of(context).lk_loading)));
    }
    return CareFormScreen(
      farmerId: widget.farmer,
      animalId: widget.animal,
      editing: care,
      onBack: context.pop,
      onSaved: (saved) => context.pop(),
    );
  }
}

class _RancherAnimalDetail extends StatefulWidget {
  const _RancherAnimalDetail({required this.id});

  final String id;

  @override
  State<_RancherAnimalDetail> createState() => _RancherAnimalDetailState();
}

class _RancherAnimalDetailState extends State<_RancherAnimalDetail> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<LivestockViewModel>();
      vm.readAnimal(widget.id);
      vm.observations.load(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<LivestockViewModel>();
    final livestock = context.watch<LivestockViewModel>();
    final state = livestock.uiState;
    final selected = state.animalDetailId == widget.id
        ? state
        : LivestockState(
            animalDetail: const ReadState(loading: true),
            animalDetailId: widget.id,
          );
    return AnimalDetailScreen(
      state: selected,
      onBack: () {
        vm.consumeMutation();
        context.pop();
      },
      onRetry: () => vm.readAnimal(widget.id),
      onEdit: () {
        vm.beginMutation();
        context.push('/rancher/animal/${widget.id}/edit');
      },
      onDeactivate: vm.deactivateAnimal,
      onReloadMutation: () => vm.reloadMutation(widget.id),
      onConsumeMutation: vm.consumeMutation,
      observations: (_) => ObservationSection(
        id: widget.id,
        state: context.watch<AnimalObservationViewModel>().uiState,
        vm: vm.observations,
        onAll: () => context.push('/rancher/animal/${widget.id}/observations'),
        onAdd: () {
          vm.observations.begin();
          context.push('/rancher/animal/${widget.id}/observation/new');
        },
      ),
    );
  }
}

class _RancherObservations extends StatelessWidget {
  const _RancherObservations({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<LivestockViewModel>().observations;
    WidgetsBinding.instance.addPostFrameCallback((_) => vm.load(id));
    return ObservationListScreen(
      id: id,
      state: context.watch<AnimalObservationViewModel>().uiState,
      vm: vm,
      onBack: context.pop,
      onAdd: () {
        vm.begin();
        context.push('/rancher/animal/$id/observation/new');
      },
    );
  }
}

class _RancherObservationForm extends StatefulWidget {
  const _RancherObservationForm({required this.id});

  final String id;

  @override
  State<_RancherObservationForm> createState() => _RancherObservationFormState();
}

class _RancherObservationFormState extends State<_RancherObservationForm> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final livestock = context.read<LivestockViewModel>();
      if (livestock.uiState.animalDetailId != widget.id) livestock.readAnimal(widget.id);
      livestock.observations.begin();
    });
  }

  @override
  Widget build(BuildContext context) {
    final livestock = context.read<LivestockViewModel>();
    final detail = context.watch<LivestockViewModel>().uiState.animalDetail.value;
    return ObservationForm(
      animal: detail?.id == widget.id ? detail : null,
      state: context.watch<AnimalObservationViewModel>().uiState,
      vm: livestock.observations,
      onBack: context.pop,
      onConfirmed: () {
        livestock.readAnimal(widget.id);
        context.pop();
      },
    );
  }
}
