import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/presentation/animal_screens.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../domain/linking_repository.dart';
import 'linking_view_model.dart';
import 'visit_visuals.dart';

const Color _dangerRed = LivestockVisuals.destructive;

String linkDate(BuildContext context, String value) => value.length >= 10 ? value.substring(0, 10) : value;

class LinkError extends StatelessWidget {
  const LinkError(this.error, {super.key});

  final AuthFailure error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = switch (error) {
      AuthFailure(status: 403) => l.lk_denied,
      AuthFailure(status: 404) => l.lk_not_found,
      AuthFailure(status: 409) => l.lk_conflict,
      AuthFailure(status: 429) => l.lk_retry_after,
      AuthFailure(status: 400) => l.lk_email_error,
      AuthFailure(code: 'LINK_LIMIT_REACHED') => l.lk_limit,
      AuthFailure(code: 'DUPLICATE_INVITATION') => l.lk_duplicate,
      AuthFailure(problem: AuthProblem.network) => l.lk_network,
      AuthFailure(problem: AuthProblem.relogin) => l.lk_session,
      AuthFailure(problem: AuthProblem.unauthorized) => l.lk_session,
      _ => l.lk_error,
    };
    return LsNotice(text, error: true);
  }
}

class LinkFeedback extends StatelessWidget {
  const LinkFeedback({super.key, required this.state, required this.onAck});

  final LinkingState state;
  final VoidCallback onAck;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.error != null) LinkError(state.error!),
        if (state.notice case final notice?)
          LsNotice(switch (notice) {
            'sent' => l.lk_sent,
            'unconfirmed' => l.lk_unconfirmed,
            'accepted' => l.lk_accepted,
            'rejected' => l.lk_rejected,
            'revoked' => l.lk_revoked,
            _ => l.lk_error,
          }),
        if (state.uncertain) ...[
          LsNotice(l.lk_uncertain, error: true),
          TextButton(
            onPressed: state.busy ? null : onAck,
            child: LsText(l.lk_ack, size: 11, color: primaryGreen),
          ),
        ],
      ],
    );
  }
}

class LinkPage extends StatelessWidget {
  const LinkPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.onRefresh,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CattleHeaderBand(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: poppinsStyle(fontSize: 24, height: 26, fontWeight: FontWeight.w700, color: primaryGreen),
                            ),
                            LsText(subtitle, size: 12, color: neutralSlate),
                          ],
                        ),
                      ),
                      if (onRefresh != null)
                        TextButton(
                          onPressed: onRefresh,
                          child: LsText(l.lk_reload, size: 10, color: primaryGreen),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LinkAvatar extends StatelessWidget {
  const LinkAvatar(this.name, {super.key, this.size = 42});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.take(2).map((part) => part.isEmpty ? '' : part[0].toUpperCase()).join();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: LivestockVisuals.mint,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: LsText(initials, size: (size * 0.34).round(), bold: true, color: primaryGreen),
    );
  }
}

class LinkCard extends StatelessWidget {
  const LinkCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: LivestockVisuals.border),
            ),
            child: child,
          ),
        ),
      );
}

class LinkMiniAction extends StatelessWidget {
  const LinkMiniAction({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.primary = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool primary;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? _dangerRed : primaryGreen;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36, minWidth: 64),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: primary ? primaryGreenAccent : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: primary ? primaryGreenAccent : color),
          ),
          alignment: Alignment.center,
          child: LsText(label, size: 10, bold: primary, color: primary ? Colors.white : color),
        ),
      ),
    );
  }
}

class InviteVetScreen extends StatefulWidget {
  const InviteVetScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<InviteVetScreen> createState() => _InviteVetScreenState();
}

class _InviteVetScreenState extends State<InviteVetScreen> {
  final _email = TextEditingController();
  bool _touched = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<LinkingViewModel>();
    final state = vm.state;
    final language = Localizations.localeOf(context).languageCode;
    final locked = state.busy || state.uncertain || state.sent != null;
    return AnimalPage(
      title: l.lk_invite,
      pinnedHeader: true,
      onBack: widget.onBack,
      busy: state.busy,
      subtitle: l.lk_invite_sub,
      children: [
        SizedBox(
          height: 124,
          child: Center(
            child: SizedBox(
              width: 108,
              height: 108,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 108,
                    height: 108,
                    decoration: const BoxDecoration(color: LivestockVisuals.mint, shape: BoxShape.circle),
                  ),
                  Transform.translate(
                    offset: const Offset(-4, -4),
                    child: Transform.rotate(
                      angle: -0.12,
                      child: Container(
                        width: 61,
                        height: 50,
                        decoration: BoxDecoration(color: primaryGreenAccent, borderRadius: BorderRadius.circular(14)),
                        alignment: Alignment.center,
                        child: const SvgIcon('link_mail_official', size: 38),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(36, 20),
                    child: Transform.rotate(
                      angle: 0.14,
                      child: Container(
                        width: 47,
                        height: 47,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 5)],
                        ),
                        alignment: Alignment.center,
                        child: const SvgIcon('link_stethoscope_official', size: 32),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            LsText('${l.lk_email} *', size: 12, bold: true),
            Semantics(
              label: l.lk_email,
              child: TextField(
                key: const ValueKey('link_email'),
                controller: _email,
                enabled: !locked,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) => setState(() => _touched = true),
                style: poppinsStyle(fontSize: 13, height: 19, color: LivestockVisuals.ink),
                decoration: livestockInputDecoration(
                  minHeight: 56,
                  radius: 13,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  hint: l.lk_email_hint,
                ),
              ),
            ),
          ],
        ),
        if (_touched && !validVetEmail(_email.text))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: LsText(l.lk_email_error, size: 11, color: const Color(0xFFAE4141)),
          ),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(color: vetShortcutBackground, borderRadius: BorderRadius.circular(13)),
          child: Row(
            children: [
              const SvgIcon('link_shield_official', size: 20),
              const SizedBox(width: 9),
              Expanded(child: LsText(l.lk_safety, size: 10, color: LivestockVisuals.secondary)),
            ],
          ),
        ),
        if (state.error != null || state.uncertain || state.notice != null || state.busy)
          LinkFeedback(state: state, onAck: vm.acknowledgeUncertain),
        LsAction(
          l.lk_send,
          expand: true,
          primary: true,
          actionKey: const ValueKey('link_send'),
          enabled: validVetEmail(_email.text) && !locked,
          onPressed: () {
            setState(() => _touched = true);
            vm.invite(_email.text, language);
          },
        ),
        if (state.sent != null) ...[
          const SizedBox(height: 8),
          LsAction(l.lk_vets, expand: true, onPressed: widget.onBack),
        ],
      ],
    );
  }
}

Future<void> showRemoveVetDialog(BuildContext context, String name, VoidCallback confirm) {
  final l = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(22),
      backgroundColor: Colors.transparent,
      child: Container(
        key: const ValueKey('remove_vet_dialog'),
        constraints: const BoxConstraints(maxWidth: 332),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.lk_remove_title,
              textAlign: TextAlign.center,
              style: poppinsStyle(fontSize: 15, fontWeight: FontWeight.w700, color: primaryGreen),
            ),
            const SizedBox(height: 10),
            LsText(name, size: 12, bold: true),
            const SizedBox(height: 8),
            Text(
              l.lk_remove_info,
              textAlign: TextAlign.center,
              style: poppinsStyle(fontSize: 12, color: LivestockVisuals.secondary),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LsAction(l.lk_cancel, primary: true, onPressed: () => Navigator.of(context).pop()),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('remove_vet_confirm'),
                    onPressed: () {
                      Navigator.of(context).pop();
                      confirm();
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      side: const BorderSide(color: _dangerRed),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: LsText(l.lk_remove, size: 11, bold: true, color: _dangerRed),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class RancherLinksScreen extends StatefulWidget {
  const RancherLinksScreen({super.key, required this.onInvite});

  final VoidCallback onInvite;

  @override
  State<RancherLinksScreen> createState() => _RancherLinksScreenState();
}

class _RancherLinksScreenState extends State<RancherLinksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<LinkingViewModel>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<LinkingViewModel>();
    final state = vm.state;
    final links = state.links;
    return LinkPage(
      title: l.lk_vets,
      subtitle: l.lk_vets_sub,
      onRefresh: vm.refresh,
      children: [
        LsAction(
          l.lk_invite,
          expand: true,
          primary: true,
          icon: 'ls_mail_official',
          enabled: !state.busy,
          onPressed: () {
            vm.newInvite();
            widget.onInvite();
          },
        ),
        const SizedBox(height: 10),
        LinkFeedback(state: state, onAck: vm.acknowledgeUncertain),
        const SizedBox(height: 10),
        LsText(l.lk_linked, bold: true),
        const SizedBox(height: 8),
        if (links.loading) LsLoading(l.lk_loading),
        if (links.error != null) LinkError(links.error!),
        if (links.value case final items?) ...[
          if (items.isEmpty) LsNotice(l.lk_no_links),
          for (final link in items)
            LinkCard(
              child: Row(
                children: [
                  LinkAvatar(link.vetName),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LsText(link.vetName, size: 11, bold: true),
                        LsText(l.lk_since(linkDate(context, link.linkedAt)), size: 9, color: neutralSlate),
                      ],
                    ),
                  ),
                  LinkMiniAction(
                    label: l.lk_remove,
                    enabled: !state.busy && !state.uncertain,
                    danger: true,
                    onTap: () => showRemoveVetDialog(context, link.vetName, () => vm.revoke(link.id)),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 8),
        LsText(l.lk_pending, bold: true),
        const SizedBox(height: 8),
        if (state.sent case final sent?) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFCF4),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFF4E7C5)),
            ),
            child: Row(
              children: [
                const SvgIcon('ls_mail_official', size: 20, color: Color(0xFFE1A62C)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LsText(sent.email, size: 11, bold: true),
                      LsText(l.lk_pending_status, size: 9, color: neutralSlate),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          LsText(l.lk_sent_receipt, size: 9, color: neutralSlate),
        ] else
          LsText(l.lk_outgoing_unavailable, size: 11, color: neutralSlate),
      ],
    );
  }
}

class VeterinarianFarmersScreen extends StatefulWidget {
  const VeterinarianFarmersScreen({
    super.key,
    required this.onDetail,
    required this.onInvitations,
  });

  final ValueChanged<String> onDetail;
  final VoidCallback onInvitations;

  @override
  State<VeterinarianFarmersScreen> createState() => _VeterinarianFarmersScreenState();
}

class _VeterinarianFarmersScreenState extends State<VeterinarianFarmersScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<LinkingViewModel>().refresh());
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<LinkingViewModel>();
    final state = vm.state;
    final farmers = state.farmers;
    return LinkPage(
      title: l.lk_farmers,
      subtitle: farmers.value != null ? l.lk_link_count(farmers.value!.length) : l.lk_farmer_sub,
      onRefresh: vm.refresh,
      children: [
        LsSearchInput(
          fieldKey: const ValueKey('link_search'),
          controller: _search,
          hint: l.lk_search,
        ),
        if (state.error != null || state.uncertain || state.notice != null || state.busy)
          LinkFeedback(state: state, onAck: vm.acknowledgeUncertain),
        LsText(l.lk_active, bold: true),
        if (farmers.loading) LsLoading(l.lk_loading),
        if (farmers.error != null) LinkError(farmers.error!),
        if (state.pending.loading) LsLoading(l.lk_loading),
        if (state.pending.error != null) LinkError(state.pending.error!),
        if (state.capacity.value case final capacity?)
          LsText(l.lk_capacity_label(capacity.active, capacity.allowed), size: 10, color: neutralSlate),
        if (farmers.value case final items?) ...[
          if (items.isEmpty)
            LsNotice(l.lk_no_links)
          else if (items.where((farmer) => farmer.name.toLowerCase().contains(_search.text.toLowerCase())).isEmpty)
            LsNotice(l.lk_no_match),
          for (final farmer in items.where(
            (farmer) => farmer.name.toLowerCase().contains(_search.text.toLowerCase()),
          ))
            LinkCard(
              onTap: () => widget.onDetail(farmer.id),
              child: Row(
                children: [
                  LinkAvatar(farmer.name),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LsText(farmer.name, size: 11, bold: true),
                        LsText(
                          '${l.lk_animals(farmer.animals)} · ${l.lk_farm_count(farmer.farms.length)}',
                          size: 10,
                          color: neutralSlate,
                        ),
                      ],
                    ),
                  ),
                  const SvgIcon('link_chevron_official', size: 17),
                ],
              ),
            ),
        ],
        Row(
          children: [
            Expanded(
              child: LsText(
                state.pending.value != null ? l.lk_pending_count(state.pending.value!.length) : l.lk_pending,
                bold: true,
              ),
            ),
            TextButton(
              onPressed: widget.onInvitations,
              child: LsText(l.lk_all, size: 11, color: primaryGreen),
            ),
          ],
        ),
        _PendingCards(state: state, vm: vm, compact: true),
        if (state.capacity.error != null) LinkError(state.capacity.error!),
      ],
    );
  }
}

class VeterinarianInvitationsScreen extends StatelessWidget {
  const VeterinarianInvitationsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<LinkingViewModel>();
    final state = vm.state;
    return AnimalPage(
      title: l.lk_invitations,
      onBack: onBack,
      busy: state.busy,
      subtitle: l.lk_requests,
      actions: TextButton(
        onPressed: state.busy ? null : vm.refresh,
        child: LsText(l.lk_reload, size: 10, color: primaryGreen),
      ),
      children: [
        LinkFeedback(state: state, onAck: vm.acknowledgeUncertain),
        _PendingCards(state: state, vm: vm),
      ],
    );
  }
}

class _PendingCards extends StatelessWidget {
  const _PendingCards({required this.state, required this.vm, this.compact = false});

  final LinkingState state;
  final LinkingViewModel vm;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final read = state.pending;
    if (read.loading) return LsLoading(l.lk_loading);
    if (read.error != null) return LinkError(read.error!);
    final items = read.value ?? const <PendingInvitation>[];
    if (read.value == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isEmpty) LsNotice(l.lk_no_requests),
        for (final item in items)
          if (compact)
            LinkCard(
              child: Row(
                children: [
                  LinkAvatar(item.farmerName),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LsText(item.farmerName, size: 11, bold: true),
                        LsText(l.lk_date(linkDate(context, item.sentDate)), size: 9, color: neutralSlate),
                      ],
                    ),
                  ),
                  LinkMiniAction(
                    label: l.lk_reject,
                    danger: true,
                    enabled: !state.busy && !state.uncertain,
                    onTap: () => vm.respond(item.id, false),
                  ),
                  const SizedBox(width: 6),
                  LinkMiniAction(
                    label: l.lk_accept,
                    primary: true,
                    enabled: !state.busy && !state.uncertain,
                    onTap: () => vm.respond(item.id, true),
                  ),
                ],
              ),
            )
          else
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: LivestockVisuals.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      LinkAvatar(item.farmerName, size: 58),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LsText(item.farmerName, size: 12, bold: true),
                            LsText(l.lk_date(linkDate(context, item.sentDate)), size: 10, color: neutralSlate),
                            LsText(l.lk_request_detail, size: 10, color: LivestockVisuals.secondary),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: ValueKey('link_reject_${item.id}'),
                          onPressed: !state.busy && !state.uncertain ? () => vm.respond(item.id, false) : null,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            side: const BorderSide(color: _dangerRed),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: LsText(l.lk_reject, size: 12, bold: true, color: _dangerRed),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: LsAction(
                          l.lk_accept,
                          primary: true,
                          actionKey: ValueKey('link_accept_${item.id}'),
                          enabled: !state.busy && !state.uncertain,
                          onPressed: () => vm.respond(item.id, true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class LinkedFarmerDetailScreen extends StatefulWidget {
  const LinkedFarmerDetailScreen({
    super.key,
    required this.id,
    required this.onBack,
    required this.onAnimals,
  });

  final String id;
  final VoidCallback onBack;
  final VoidCallback onAnimals;

  @override
  State<LinkedFarmerDetailScreen> createState() => _LinkedFarmerDetailScreenState();
}

class _LinkedFarmerDetailScreenState extends State<LinkedFarmerDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<LinkingViewModel>();
      vm.refresh();
      vm.readFarms(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = context.watch<LinkingViewModel>().state;
    final scoped = state.farmerContext == widget.id;
    final denied = scoped && (state.farms.error?.status == 403 || state.farms.error?.status == 404);
    final farmer = state.farmers.value?.where((item) => item.id == widget.id).firstOrNull;
    final link = state.links.value?.where((item) => item.farmerId == widget.id).firstOrNull;
    final visible = denied ? null : farmer;
    return AnimalPage(
      title: visible?.name ?? l.lk_farmers,
      onBack: widget.onBack,
      subtitle: l.lk_farmer_sub,
      children: [
        if (state.farmers.loading) LsLoading(l.lk_loading),
        if (state.farmers.error != null) LinkError(state.farmers.error!),
        if (state.farmers.value != null && visible == null) LsNotice(l.lk_detail_lost, error: true),
        if (visible != null) ...[
          LinkCard(
            child: Row(
              children: [
                LinkAvatar(visible.name, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LsText(visible.name, size: 11, bold: true),
                      if (link != null) LsText(l.lk_since(linkDate(context, link.linkedAt)), size: 9, color: neutralSlate),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: LivestockVisuals.mint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: LsText(l.lk_access_active, size: 9, bold: true, color: primaryGreen),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        LsText(l.lk_farms, size: 13, bold: true),
        if (scoped && state.farms.loading) LsLoading(l.lk_loading),
        if (scoped && state.farms.error != null) LinkError(state.farms.error!),
        if (!scoped) LsLoading(l.lk_loading),
        if (scoped) if (state.farms.value case final farms?) ...[
          if (farms.isEmpty) LsNotice(l.lk_no_farms),
          for (final farm in farms)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LivestockVisuals.border),
              ),
              child: Column(
                children: [
                  _FarmerInfoRow(icon: 'link_farm_official', label: l.lk_establishment, value: farm.name),
                  const Divider(height: 1, color: LivestockVisuals.border),
                  _FarmerInfoRow(
                    icon: 'link_location_official',
                    label: l.ls_location,
                    value: (farm.location?.trim().isNotEmpty ?? false) ? farm.location! : l.ls_no_location,
                  ),
                ],
              ),
            ),
          if (visible != null)
            LsAction(
              l.lk_view_animals,
              expand: true,
              primary: true,
              icon: 'link_animals_action_official',
              iconSize: 24,
              actionKey: const ValueKey('linked_view_animals'),
              onPressed: widget.onAnimals,
            ),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () {
              context.read<LinkingViewModel>().refresh();
              context.read<LinkingViewModel>().readFarms(widget.id);
            },
            child: LsText(l.lk_reload, size: 11, color: primaryGreen),
          ),
        ),
      ],
    );
  }
}

class _FarmerInfoRow extends StatelessWidget {
  const _FarmerInfoRow({required this.icon, required this.label, required this.value});

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(width: 24, child: SvgIcon(icon, size: 21)),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LsText(label, size: 10, color: neutralSlate),
                  LsText(value, size: 11, bold: true, color: primaryGreen),
                ],
              ),
            ),
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// Farmer upcoming visits
// ---------------------------------------------------------------------------

class FarmerVisitCards extends StatelessWidget {
  const FarmerVisitCards({super.key, required this.items, required this.onSelect});

  final List<FarmerVisit> items;
  final ValueChanged<FarmerVisit> onSelect;

  @override
  Widget build(BuildContext context) {
    return VisitClock(
      visits: items.map((item) => item.visit).toList(),
      builder: (context, now) => Column(
        children: [
          for (final item in items)
            _FarmerVisitCard(item: item, now: now, onTap: () => onSelect(item)),
        ],
      ),
    );
  }
}

class _FarmerVisitCard extends StatelessWidget {
  const _FarmerVisitCard({required this.item, required this.now, required this.onTap});

  final FarmerVisit item;
  final int now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visit = item.visit;
    final status = displayStatus(visit, now);
    final style = visitStatusStyle(AppLocalizations.of(context), status);
    return GestureDetector(
      key: ValueKey('farmer_visit_${visit.id}'),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 66),
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: LivestockVisuals.border),
        ),
        child: Row(
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(color: style.fill, borderRadius: BorderRadius.circular(11)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LsText(visitDate(context, visit.time, 'd'), size: 16, bold: true, color: style.ink),
                  LsText(
                    visitDate(context, visit.time, 'MMM').toUpperCase(),
                    size: 7,
                    bold: true,
                    color: style.ink,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            VisitStatusDot(status),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LsText(
                    [visit.animal, visit.reason?.trim().isNotEmpty == true ? visit.reason : null]
                        .whereType<String>()
                        .join(' · '),
                    size: 11,
                    bold: true,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const SvgIcon('ic_clock', size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: LsText(
                          '${visitTime(context, visit.time)} · ${item.vetName}',
                          size: 9,
                          color: neutralSlate,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SvgIcon('visit_chevron_official', size: 17),
          ],
        ),
      ),
    );
  }
}

class FarmerUpcomingHome extends StatefulWidget {
  const FarmerUpcomingHome({super.key, required this.onAll, required this.onSelect});

  final VoidCallback onAll;
  final ValueChanged<FarmerVisit> onSelect;

  @override
  State<FarmerUpcomingHome> createState() => _FarmerUpcomingHomeState();
}

class _FarmerUpcomingHomeState extends State<FarmerUpcomingHome> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<FarmerVisitsViewModel>().load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.read<FarmerVisitsViewModel>().load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<FarmerVisitsViewModel>();
    final state = vm.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: LsText(l.ls_upcoming_visits, bold: true)),
            TextButton(
              onPressed: widget.onAll,
              child: LsText(l.ls_view_visits, size: 11, bold: true, color: primaryGreen),
            ),
          ],
        ),
        _FarmerVisitsRead(
          state: state,
          onRetry: vm.load,
          builder: (items) => FarmerVisitCards(items: items.take(3).toList(), onSelect: widget.onSelect),
        ),
      ],
    );
  }
}

class FarmerUpcomingScreen extends StatefulWidget {
  const FarmerUpcomingScreen({super.key, required this.onBack, required this.onSelect});

  final VoidCallback onBack;
  final ValueChanged<FarmerVisit> onSelect;

  @override
  State<FarmerUpcomingScreen> createState() => _FarmerUpcomingScreenState();
}

class _FarmerUpcomingScreenState extends State<FarmerUpcomingScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<FarmerVisitsViewModel>().load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) context.read<FarmerVisitsViewModel>().load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<FarmerVisitsViewModel>();
    return AnimalPage(
      title: l.ls_upcoming_visits,
      onBack: widget.onBack,
      subtitle: l.fv_subtitle,
      children: [
        _FarmerVisitsRead(
          state: vm.state,
          onRetry: vm.load,
          builder: (items) => FarmerVisitCards(items: items, onSelect: widget.onSelect),
        ),
      ],
    );
  }
}

class _FarmerVisitsRead extends StatelessWidget {
  const _FarmerVisitsRead({required this.state, required this.onRetry, required this.builder});

  final FarmerVisitsState state;
  final VoidCallback onRetry;
  final Widget Function(List<FarmerVisit> items) builder;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (state.loading) return LsLoading(l.lk_loading);
    if (state.error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VisitReadError(state.error!),
          LsAction(l.lk_reload, onPressed: onRetry),
        ],
      );
    }
    final items = state.items;
    if (items == null) return const SizedBox.shrink();
    return VisitClock(
      visits: items.map((item) => item.visit).toList(),
      builder: (context, now) {
        final scheduled = items
            .where((item) => displayStatus(item.visit, now) == VisitDisplayStatus.scheduled)
            .toList();
        if (scheduled.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                const SvgIcon('ic_calendar', size: 28, color: neutralSlate),
                const SizedBox(height: 8),
                LsText(l.fv_empty, size: 12, color: neutralSlate, textAlign: TextAlign.center),
              ],
            ),
          );
        }
        return builder(scheduled);
      },
    );
  }
}

class FarmerVisitDetailScreen extends StatefulWidget {
  const FarmerVisitDetailScreen({super.key, required this.id, required this.onBack});

  final String id;
  final VoidCallback onBack;

  @override
  State<FarmerVisitDetailScreen> createState() => _FarmerVisitDetailScreenState();
}

class _FarmerVisitDetailScreenState extends State<FarmerVisitDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<FarmerVisitsViewModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<FarmerVisitsViewModel>();
    final state = vm.state;
    return VisitClock(
      visits: state.items?.map((item) => item.visit).toList() ?? const [],
      builder: (context, now) {
        final item = state.items
            ?.where((entry) =>
                entry.visit.id == widget.id && displayStatus(entry.visit, now) == VisitDisplayStatus.scheduled)
            .firstOrNull;
        final animalLabel = item == null
            ? ''
            : [
                item.visit.animal,
                if (item.animalCode != item.visit.animal) item.animalCode,
              ].whereType<String>().join(' · ');
        return AnimalPage(
          title: l.vis_detail,
          onBack: widget.onBack,
          subtitle: item?.visit.reason,
          children: [
            if (state.loading) LsLoading(l.lk_loading),
            if (state.error != null) VisitReadError(state.error!),
            if (state.items != null && item == null) LsNotice(l.vis_missing, error: true),
            if (item != null)
              VisitDetailInformation(
                item: item.visit,
                vetName: item.vetName,
                animalLabel: animalLabel,
                activityType: item.visit.type == 'CONTROL' ? l.fv_control : l.lk_visit,
              ),
          ],
        );
      },
    );
  }
}

