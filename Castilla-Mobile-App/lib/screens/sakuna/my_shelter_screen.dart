import '../../utils/barangay_name.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/tr.dart';
import '../../services/api_client.dart';
import '../../services/barangay_service.dart';
import '../../services/citizen_session_service.dart';
import '../../services/shelter_records_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/date_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_date_field.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/empty_state.dart';

/// The resident's own shelter stays and relief (owner, 2026-10-27, Phase 3),
/// as on the website's Emergency page ("My Shelter and Relief"). A released
/// item is confirmed here, beside the paper signature, never instead of it;
/// a mistake is sent as a support ticket; and, while the LGU has it on, a
/// household list is kept ready for check-in, with consent.
typedef _Data = ({ShelterRecords records, HouseholdState household});

class MyShelterScreen extends StatefulWidget {
  const MyShelterScreen({super.key});

  @override
  State<MyShelterScreen> createState() => _MyShelterScreenState();
}

class _MyShelterScreenState extends State<MyShelterScreen> {
  int _generation = 0;
  String? _answering;

  Future<_Data> _load() async {
    final results = await Future.wait<Object>([ShelterRecordsService.load(), ShelterRecordsService.loadHousehold()]);
    return (records: results[0] as ShelterRecords, household: results[1] as HouseholdState);
  }

  void _say(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: error ? AppColors.rose600 : null),
    );
  }

  Future<void> _answer(ReliefItem r, bool received, VoidCallback reload) async {
    if (_answering != null) return;
    String? note;
    if (!received) {
      note = await _askText(
        context,
        title: tr('Not received'),
        hint: tr('Tell the office what happened (optional). They will check the release.'),
        required: false,
      );
      if (note == null) return;
    }
    setState(() => _answering = r.ref);
    try {
      await ShelterRecordsService.acknowledge(r.ref, received: received, note: note);
      if (!mounted) return;
      _say(received ? tr('Thank you. Recorded as received.') : tr('Recorded as not received. The office has been told.'));
      reload();
    } on ApiException catch (e) {
      if (mounted) _say(e.message(), error: true);
    } catch (_) {
      if (mounted) _say(tr('Could not record your answer.'), error: true);
    } finally {
      if (mounted) setState(() => _answering = null);
    }
  }

  Future<void> _report(String ref) async {
    final message = await _askText(
      context,
      title: '${tr('Report a mistake')} · $ref',
      hint: tr('This is sent as a support ticket; the office replies there.'),
      required: true,
    );
    if (message == null || message.trim().length < 5) return;
    try {
      final ticket = await ShelterRecordsService.reportMistake(ref, message);
      if (mounted) _say('${tr('Sent as support ticket')} ${ticket ?? ''}');
    } on ApiException catch (e) {
      if (mounted) _say(e.message(), error: true);
    } catch (_) {
      if (mounted) _say(tr('Could not send your report.'), error: true);
    }
  }

  Future<void> _openDetails({required String title, required String ref, required List<(String, String)> rows}) async {
    final report = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _DetailsSheet(title: title, rows: rows),
    );
    if (report == true && mounted) await _report(ref);
  }

  void _openStay(ShelterStay s) => _openDetails(
    title: s.center ?? tr('Evacuation center'),
    ref: s.ref,
    rows: [
      (tr('Reference'), s.ref),
      if (s.checkedIn != null) (tr('Checked in'), shortDate(s.checkedIn!)),
      if (s.checkedOut != null) (tr('Left the center'), shortDate(s.checkedOut!)),
      if (s.members.isNotEmpty) (tr('Family'), s.members.join('\n')),
    ],
  );

  void _openRelief(ReliefItem i) => _openDetails(
    title: i.line,
    ref: i.ref,
    rows: [
      (tr('Reference'), i.ref),
      if (i.releasedAt != null) (tr('Released on'), shortDate(i.releasedAt!)),
      if (i.operation != null) (tr('Response'), i.operation!),
      if (i.where != null) (tr('Where'), i.where!),
      if (i.acknowledgement != null)
        (
          tr('Your answer'),
          [
            i.acknowledgement == 'received' ? tr('You confirmed this was received') : tr('You said this was not received'),
            if (i.acknowledgedAt != null) shortDate(i.acknowledgedAt!),
          ].join(' · '),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('My Shelter and Relief'))),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => _generation++),
        child: AsyncStateView<_Data>(
          key: ValueKey('shelter-$_generation'),
          loader: _load,
          builder: (context, data, reload) {
            final r = data.records;
            final toConfirm = [for (final i in r.relief) if (i.canAcknowledge) i];
            final released = [for (final i in r.relief) if (!i.canAcknowledge) i];
            final hasRecords = r.stays.isNotEmpty || r.relief.isNotEmpty;
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenGutter,
                AppSpacing.md,
                AppSpacing.screenGutter,
                AppSpacing.scrollEnd + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (r.enabled && !r.linked)
                  EmptyState(
                    icon: Icons.link_rounded,
                    title: tr('No records yet'),
                    description: tr('Your records appear here once your account is linked to the resident registry (after the Municipality verifies it).'),
                  )
                else if (r.enabled && !hasRecords)
                  EmptyState(
                    icon: Icons.night_shelter_outlined,
                    title: tr('No records yet'),
                    description: tr('No stay or relief is on record for your family yet.'),
                  ),
                if (hasRecords) ...[
                  _Summary(stays: r.stays.length, relief: r.relief.length, toConfirm: toConfirm.length),
                  const SizedBox(height: AppSpacing.sectionGap),
                ],
                if (toConfirm.isNotEmpty) ...[
                  _Heading(tr('Did your family receive this?')),
                  for (final item in toConfirm)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
                      child: _ConfirmCard(
                        item: item,
                        busy: _answering == item.ref,
                        onAnswer: (received) => _answer(item, received, reload),
                        onOpen: () => _openRelief(item),
                      ),
                    ),
                  const _SignatureNote(),
                  const SizedBox(height: AppSpacing.sectionGap),
                ],
                if (r.stays.isNotEmpty) ...[
                  _Heading(tr('Stays')),
                  _RowsCard(children: [for (final s in r.stays) _StayRow(stay: s, onTap: () => _openStay(s))]),
                  const SizedBox(height: AppSpacing.sectionGap),
                ],
                if (released.isNotEmpty) ...[
                  _Heading(tr('Relief Released')),
                  _RowsCard(children: [for (final i in released) _ReliefRow(item: i, onTap: () => _openRelief(i))]),
                  const SizedBox(height: AppSpacing.sectionGap),
                ],
                if (data.household.enabled) _HouseholdSection(household: data.household.household, onChanged: reload),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A short text, asked for in a sheet; null when cancelled.
Future<String?> _askText(BuildContext context, {required String title, required String hint, required bool required}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _TextSheet(title: title, hint: hint, required: required),
  );
}

/// The sheet owns its text field's controller and disposes it with itself:
/// disposed when the sheet's future completed, it was still listened to while
/// the sheet animated closed (a red error screen on the demo, 2026-10-27).
class _TextSheet extends StatefulWidget {
  const _TextSheet({required this.title, required this.hint, required this.required});
  final String title;
  final String hint;
  final bool required;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.sheetPadding,
        AppSpacing.sheetPadding,
        AppSpacing.sheetPadding,
        AppSpacing.sheetPadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: AppTypography.cardTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(widget.hint, style: AppTypography.helper),
          const SizedBox(height: AppSpacing.md),
          AppTextField(controller: _controller, maxLines: 4, maxLength: widget.required ? 2000 : 500),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(label: tr('Cancel'), variant: AppButtonVariant.secondary, onPressed: () => Navigator.pop(context)),
              ),
              const SizedBox(width: AppSpacing.inlineGap),
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (_, value, _) => AppButton(
                    label: tr('Send'),
                    onPressed: widget.required && value.text.trim().length < 5 ? null : () => Navigator.pop(context, value.text),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.headingGap),
    child: Text(text, style: AppTypography.subsectionLabel),
  );
}

/// Three counts at a glance: stays, relief, and what still waits for an answer.
class _Summary extends StatelessWidget {
  const _Summary({required this.stays, required this.relief, required this.toConfirm});
  final int stays;
  final int relief;
  final int toConfirm;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.sm),
    child: IntrinsicHeight(
      child: Row(
        children: [
          Expanded(child: _Tally(icon: Icons.night_shelter_rounded, count: stays, label: tr('Stays'))),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(child: _Tally(icon: Icons.inventory_2_rounded, count: relief, label: tr('Relief'))),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(
            child: _Tally(icon: Icons.task_alt_rounded, count: toConfirm, label: tr('To confirm'), accent: toConfirm > 0),
          ),
        ],
      ),
    ),
  );
}

class _Tally extends StatelessWidget {
  const _Tally({required this.icon, required this.count, required this.label, this.accent = false});
  final IconData icon;
  final int count;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      children: [
        Icon(icon, size: AppSizes.iconBase, color: accent ? AppColors.gold600 : AppColors.brand600),
        const SizedBox(height: AppSpacing.xs),
        Text('$count', style: AppTypography.sectionTitle.copyWith(color: accent ? AppColors.gold700 : AppColors.navy900)),
        Text(label, style: AppTypography.helper, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}

/// A round icon at the start of a row.
class _IconDisc extends StatelessWidget {
  const _IconDisc(this.icon, {this.gold = false});
  final IconData icon;
  final bool gold;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSizes.avatarMd,
    height: AppSizes.avatarMd,
    decoration: BoxDecoration(color: gold ? AppColors.gold50 : AppColors.brand50, shape: BoxShape.circle),
    child: Icon(icon, size: AppSizes.iconBase, color: gold ? AppColors.gold700 : AppColors.brand600),
  );
}

IconData _reliefIcon(String item) {
  final i = item.toLowerCase();
  if (i.contains('food') || i.contains('rice')) return Icons.rice_bowl_rounded;
  if (i.contains('hygiene')) return Icons.soap_rounded;
  if (i.contains('sleep') || i.contains('mat') || i.contains('blanket')) return Icons.bed_rounded;
  if (i.contains('water')) return Icons.water_drop_rounded;
  if (i.contains('medic')) return Icons.medical_services_rounded;
  return Icons.inventory_2_rounded;
}

String _reliefLine(ReliefItem i) => [if (i.releasedAt != null) shortDate(i.releasedAt!), ?i.operation].join(' · ');

String _stayDates(ShelterStay s) {
  final a = s.checkedIn?.toLocal();
  final b = s.checkedOut?.toLocal();
  if (a == null) return b == null ? '' : shortDate(b);
  if (b == null) return '${tr('Since')} ${shortDate(a)}';
  final start = a.year == b.year ? DateFormat('MMM d').format(a) : shortDate(a);
  return '$start – ${shortDate(b)}';
}

/// Rows in one card, divided by hairlines.
class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: AppSpacing.lg + AppSizes.avatarMd + AppSpacing.md,
                  color: AppColors.border,
                ),
              children[i],
            ],
          ],
        ),
      ),
    ),
  );
}

class _StayRow extends StatelessWidget {
  const _StayRow({required this.stay, required this.onTap});
  final ShelterStay stay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dates = _stayDates(stay);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _IconDisc(Icons.night_shelter_rounded),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stay.center ?? tr('Evacuation center'), style: AppTypography.cardTitle),
                  if (dates.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(dates, style: AppTypography.helper),
                  ],
                  if (stay.members.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _Faces(stay.members),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (stay.staying)
              _Pill(tr('Staying now'))
            else
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    decoration: BoxDecoration(color: AppColors.emerald50, borderRadius: BorderRadius.circular(AppRadius.full)),
    child: Text(text, style: AppTypography.labelText.copyWith(color: AppColors.emerald700)),
  );
}

/// The family as initials, with a count.
class _Faces extends StatelessWidget {
  const _Faces(this.names);
  final List<String> names;

  static String _initials(String name) {
    final n = name.trim();
    return n.isEmpty ? '?' : n.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final shown = names.take(4).toList();
    final more = names.length - shown.length;
    final count = '${names.length} ${tr('people')}';
    return Semantics(
      label: count,
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < shown.length; i++)
            Align(
              widthFactor: i == shown.length - 1 && more == 0 ? 1 : 0.75,
              child: _Initial(_initials(shown[i])),
            ),
          if (more > 0) _Initial('+$more'),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: Text(count, style: AppTypography.helper, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSizes.avatarSm,
    height: AppSizes.avatarSm,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.gold100,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.surface, width: 2),
    ),
    child: Text(text, style: AppTypography.labelText.copyWith(color: AppColors.navy900, fontWeight: FontWeight.w700)),
  );
}

/// A released item that still waits for the family's answer.
class _ConfirmCard extends StatelessWidget {
  const _ConfirmCard({required this.item, required this.busy, required this.onAnswer, required this.onOpen});
  final ReliefItem item;
  final bool busy;
  final ValueChanged<bool> onAnswer;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final line = _reliefLine(item);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Row(
              children: [
                _IconDisc(_reliefIcon(item.item), gold: true),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.line, style: AppTypography.cardTitle),
                      if (line.isNotEmpty) Text(line, style: AppTypography.helper),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: AppButton(label: tr('Received'), loading: busy, onPressed: busy ? null : () => onAnswer(true))),
              const SizedBox(width: AppSpacing.inlineGap),
              Expanded(
                child: AppButton(
                  label: tr('Not received'),
                  variant: AppButtonVariant.secondary,
                  onPressed: busy ? null : () => onAnswer(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Confirming here sits beside the paper signature, never instead of it.
class _SignatureNote extends StatelessWidget {
  const _SignatureNote();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.draw_outlined, size: AppSizes.iconSm, color: AppColors.textMuted),
      const SizedBox(width: AppSpacing.xs),
      Expanded(child: Text(tr('This does not replace your signature on the paper sheet.'), style: AppTypography.fine)),
    ],
  );
}

class _ReliefRow extends StatelessWidget {
  const _ReliefRow({required this.item, required this.onTap});
  final ReliefItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final line = item.releasedAt == null ? '' : shortDate(item.releasedAt!);
    final answer = item.acknowledgement;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            _IconDisc(_reliefIcon(item.item), gold: true),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.line, style: AppTypography.cardTitle),
                  if (line.isNotEmpty) Text(line, style: AppTypography.helper, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (answer != null) ...[
              const SizedBox(width: AppSpacing.sm),
              _AnswerMark(received: answer == 'received'),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnswerMark extends StatelessWidget {
  const _AnswerMark({required this.received});
  final bool received;

  @override
  Widget build(BuildContext context) {
    final color = received ? AppColors.emerald700 : AppColors.amber700;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(received ? Icons.check_circle_rounded : Icons.error_rounded, size: AppSizes.iconSm, color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(received ? tr('Received') : tr('Not received'), style: AppTypography.labelText.copyWith(color: color)),
      ],
    );
  }
}

/// A stay's or an item's details, with Report a mistake. Pops true to report.
class _DetailsSheet extends StatelessWidget {
  const _DetailsSheet({required this.title, required this.rows});
  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.sheetPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: Text(label, style: AppTypography.helper)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(flex: 3, child: Text(value, style: AppTypography.bodyText)),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: tr('Report a mistake'),
            icon: Icons.flag_outlined,
            variant: AppButtonVariant.secondary,
            fullWidth: true,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ),
  );
}

/// The household list, kept ready for check-in, while the LGU has it on.
class _HouseholdSection extends StatelessWidget {
  const _HouseholdSection({required this.household, required this.onChanged});
  final HouseholdList? household;
  final VoidCallback onChanged;

  Future<void> _edit(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => HouseholdListScreen(existing: household)),
    );
    if (saved == true) onChanged();
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await AppDialogs.confirm(
      context,
      title: tr('Delete'),
      message: tr('Delete your household list? Staff will fill the check-in form by hand.'),
      confirmLabel: tr('Delete'),
      danger: true,
    );
    if (!ok) return;
    try {
      await ShelterRecordsService.withdrawHousehold();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Your household list is deleted.'))));
      }
      onChanged();
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = household;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(tr('Household List for Evacuation')),
        AppCard(
          child: h == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const _IconDisc(Icons.family_restroom_rounded),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: Text(tr('Ready for a faster check-in if you evacuate.'), style: AppTypography.bodyText)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(label: tr('Prepare my household list'), fullWidth: true, onPressed: () => _edit(context)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _IconDisc(Icons.family_restroom_rounded),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Brgy. ${barangayDisplayName(h.barangay)}${h.purok == null ? '' : ', ${h.purok}'}',
                                style: AppTypography.cardTitle,
                              ),
                              if (h.updatedAt != null)
                                Text('${tr('Updated')} ${shortDate(h.updatedAt!)}', style: AppTypography.helper),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (h.members.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _Faces([for (final m in h.members) m.name]),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(label: tr('Edit'), variant: AppButtonVariant.secondary, onPressed: () => _edit(context)),
                        ),
                        const SizedBox(width: AppSpacing.inlineGap),
                        Expanded(
                          child: AppButton(label: tr('Delete'), variant: AppButtonVariant.ghost, onPressed: () => _delete(context)),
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

/// Preparing or changing the household list. Saved only with consent.
class HouseholdListScreen extends StatefulWidget {
  const HouseholdListScreen({super.key, this.existing});
  final HouseholdList? existing;

  @override
  State<HouseholdListScreen> createState() => _HouseholdListScreenState();
}

class _HouseholdListScreenState extends State<HouseholdListScreen> {
  late String? _barangay = widget.existing?.barangay ?? context.read<CitizenSessionService>().account?.barangay;
  late final _sitio = TextEditingController(text: widget.existing?.sitio ?? '');
  late final _purok = TextEditingController(text: widget.existing?.purok ?? '');
  late final List<HouseholdPerson> _people = [
    for (final m in widget.existing?.members ?? const <HouseholdPerson>[])
      HouseholdPerson(name: m.name, relation: m.relation, sex: m.sex, dob: m.dob, vulnerability: m.vulnerability),
  ];
  bool _consent = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (_people.isEmpty) _people.add(HouseholdPerson());
  }

  @override
  void dispose() {
    _sitio.dispose();
    _purok.dispose();
    super.dispose();
  }

  bool get _ready => _consent && (_barangay ?? '').isNotEmpty && _people.any((p) => p.name.trim().isNotEmpty);

  Future<void> _save() async {
    if (!_ready || _saving) return;
    setState(() => _saving = true);
    try {
      await ShelterRecordsService.saveHousehold(
        consent: _consent,
        barangay: _barangay!,
        sitio: _sitio.text,
        purok: _purok.text,
        members: _people,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Your household list is saved.'))));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.explain())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final barangays = BarangayService.names;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Household List for Evacuation'))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenGutter,
          AppSpacing.md,
          AppSpacing.screenGutter,
          AppSpacing.scrollEnd + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          DropdownButtonFormField<String>(
            initialValue: barangays.contains(_barangay) ? _barangay : null,
            decoration: const InputDecoration(labelText: 'Barangay'),
            items: [for (final b in barangays) DropdownMenuItem(value: b, child: Text(b))],
            onChanged: (v) => setState(() => _barangay = v),
          ),
          const SizedBox(height: AppSpacing.fieldGap),
          AppTextField(label: 'Sitio', controller: _sitio, maxLength: 120),
          AppTextField(label: 'Purok', controller: _purok, maxLength: 80),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _people.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
              child: _PersonCard(
                key: ObjectKey(_people[i]),
                index: i,
                person: _people[i],
                onChanged: () => setState(() {}),
                onRemove: _people.length == 1 ? null : () => setState(() => _people.removeAt(i)),
              ),
            ),
          if (_people.length < 30)
            TextButton(
              onPressed: () => setState(() => _people.add(HouseholdPerson())),
              child: Text(tr('+ Add a person')),
            ),
          const SizedBox(height: AppSpacing.md),
          CheckboxListTile(
            value: _consent,
            onChanged: (v) => setState(() => _consent = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(
              tr("I agree that the Municipality keeps this list, including children's details, only for check-in at an evacuation center. I can delete it at any time."),
              style: AppTypography.helper,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: tr('Save list'), fullWidth: true, loading: _saving, onPressed: _ready ? _save : null),
        ],
      ),
    );
  }
}

class _PersonCard extends StatefulWidget {
  const _PersonCard({super.key, required this.index, required this.person, required this.onChanged, this.onRemove});
  final int index;
  final HouseholdPerson person;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  State<_PersonCard> createState() => _PersonCardState();
}

class _PersonCardState extends State<_PersonCard> {
  late final _name = TextEditingController(text: widget.person.name);
  late final _relation = TextEditingController(text: widget.person.relation);

  @override
  void dispose() {
    _name.dispose();
    _relation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: tr('Full name'),
            controller: _name,
            maxLength: 160,
            onChanged: (v) {
              p.name = v;
              widget.onChanged();
            },
          ),
          AppTextField(
            label: tr('Relation'),
            hintText: widget.index == 0 ? 'Head' : null,
            controller: _relation,
            maxLength: 60,
            onChanged: (v) => p.relation = v,
          ),
          DropdownButtonFormField<String>(
            initialValue: p.sex,
            decoration: InputDecoration(labelText: tr('Sex')),
            items: [
              DropdownMenuItem(value: 'Male', child: Text(tr('Male'))),
              DropdownMenuItem(value: 'Female', child: Text(tr('Female'))),
            ],
            onChanged: (v) => setState(() => p.sex = v),
          ),
          const SizedBox(height: AppSpacing.fieldGap),
          AppDateField(
            label: tr('Birth date'),
            value: p.dob,
            lastDate: DateTime.now(),
            onChanged: (d) => setState(() => p.dob = d),
          ),
          const SizedBox(height: AppSpacing.fieldGap),
          DropdownButtonFormField<String?>(
            initialValue: p.vulnerability,
            decoration: InputDecoration(labelText: tr('Needs special care')),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(tr('No special care needed'))),
              for (final v in householdVulnerabilities) DropdownMenuItem<String?>(value: v, child: Text(v)),
            ],
            onChanged: (v) => setState(() => p.vulnerability = v),
          ),
          if (widget.onRemove != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: widget.onRemove, child: Text(tr('Remove'))),
            ),
        ],
      ),
    );
  }
}
