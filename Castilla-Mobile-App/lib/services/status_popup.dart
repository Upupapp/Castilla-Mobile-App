import '../l10n/tr.dart';
import '../models/request_milestones.dart';
import '../models/service_request.dart';
import '../theme/tulong_status.dart';

enum StatusPopupKind {
  verification,

  approved,

  release,

  released,

  flagged,

  rejected,
}

extension StatusPopupKindX on StatusPopupKind {
  String get status => switch (this) {
    StatusPopupKind.verification => RequestMilestones.underVerification,
    StatusPopupKind.approved => RequestMilestones.approved,
    StatusPopupKind.release => RequestMilestones.markToRelease,
    StatusPopupKind.released => RequestMilestones.released,
    StatusPopupKind.flagged => RequestMilestones.underReview,
    StatusPopupKind.rejected => RequestMilestones.rejected,
  };

  bool get isException => this == StatusPopupKind.flagged || this == StatusPopupKind.rejected;
}

StatusPopupKind? statusPopupForStatus(String? status) => switch (status) {
  RequestMilestones.underVerification || TulongStatus.initialScreening || TulongStatus.assessment =>
    StatusPopupKind.verification,
  RequestMilestones.approved || TulongStatus.assistanceProcessing => StatusPopupKind.approved,
  RequestMilestones.markToRelease || TulongStatus.readyForRelease => StatusPopupKind.release,
  RequestMilestones.released || TulongStatus.completed => StatusPopupKind.released,
  RequestMilestones.underReview || TulongStatus.needsRequirements => StatusPopupKind.flagged,
  RequestMilestones.rejected => StatusPopupKind.rejected,
  _ => null,
};

List<FlaggedRequirement> openFlags(ServiceRequest request) => [
  for (final f in request.flaggedRequirements)
    if (!f.isResolved) f,
];

const _checking = {
  RequestMilestones.underVerification,
  TulongStatus.initialScreening,
  TulongStatus.assessment,
  TulongStatus.returnedForReassessment,
};

const _approvedOrLater = {
  RequestMilestones.approved,
  RequestMilestones.markToRelease,
  RequestMilestones.released,
  TulongStatus.assistanceProcessing,
  TulongStatus.readyForRelease,
  TulongStatus.completed,
};

const _waitingToBeClaimed = {RequestMilestones.markToRelease, TulongStatus.readyForRelease};

const _handedOver = {RequestMilestones.released, TulongStatus.completed};

const _correction = {RequestMilestones.underReview, TulongStatus.needsRequirements};

bool statusPopupApplies(ServiceRequest request, StatusPopupKind kind) {
  if (request.category != ServiceCategory.tulong && request.category != ServiceCategory.dokyu) {
    return false;
  }
  final current = request.status;
  return switch (kind) {
    StatusPopupKind.verification => _checking.contains(current),
    StatusPopupKind.approved => _approvedOrLater.contains(current),
    StatusPopupKind.release => _waitingToBeClaimed.contains(current),
    StatusPopupKind.released => _handedOver.contains(current),
    StatusPopupKind.flagged => _correction.contains(current) && openFlags(request).isNotEmpty,
    StatusPopupKind.rejected => current == RequestMilestones.rejected,
  };
}

String statusPopupKey(String requestId, StatusPopupKind kind) => '$requestId|${kind.status}';

enum StatusPopupPrimary {
  close,

  claimDetails,

  replace,

  applyAgain,
}

class ChecklistRow {
  final String label;

  final bool flagged;

  final bool more;

  const ChecklistRow(this.label, {this.flagged = false, this.more = false});

  @override
  bool operator ==(Object other) =>
      other is ChecklistRow && other.label == label && other.flagged == flagged && other.more == more;

  @override
  int get hashCode => Object.hash(label, flagged, more);

  @override
  String toString() => flagged ? '[!] $label' : label;
}

const checklistCapacity = 4;

List<ChecklistRow> checklistFor(ServiceRequest request) {
  final open = {for (final f in openFlags(request)) f.requirementLabel.trim()};
  final labels = <String>[];
  void add(String label) {
    final l = label.trim();
    if (l.isNotEmpty && !labels.contains(l)) labels.add(l);
  }

  for (final a in request.attachments) {
    add(a.documentTypeLabel);
  }
  for (final f in openFlags(request)) {
    add(f.requirementLabel);
  }
  final rows = [for (final l in labels) ChecklistRow(l, flagged: open.contains(l))];
  if (rows.length <= checklistCapacity) return rows;
  const room = checklistCapacity - 1;
  final keep = <ChecklistRow>{...rows.where((r) => r.flagged).take(room)};
  for (final r in rows) {
    if (keep.length >= room) break;
    keep.add(r);
  }
  final shown = [
    for (final r in rows)
      if (keep.contains(r)) r,
  ];
  return [...shown, ChecklistRow('+${rows.length - shown.length} ${tr('more')}', more: true)];
}

const ticketHeader = 'CLAIM TICKET · CASTILLA';

const stampWord = 'APPROVED';
const stampCity = 'MUNICIPALITY OF CASTILLA';

class StatusPopupContent {
  final StatusPopupKind kind;
  final String reference;
  final String title;
  final String subtitle;
  final String buttonLabel;

  final String paperLine;

  final String ticketCode;

  final String ticketLabel;

  final String ribbonText;

  final StatusPopupPrimary primary;

  final String? reasonHeading;

  final List<String> reasonLines;

  final List<ChecklistRow> checklist;

  final String? focusFlaggedId;

  final String noteText;

  const StatusPopupContent({
    required this.kind,
    required this.reference,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    String? paperLine,
    String? ticketCode,
    this.ticketLabel = 'REFERENCE',
    this.ribbonText = 'RELEASED',
    this.primary = StatusPopupPrimary.close,
    this.reasonHeading,
    this.reasonLines = const [],
    this.checklist = const [],
    this.focusFlaggedId,
    this.noteText = 'Not approved',
  }) : paperLine = paperLine ?? reference,
       ticketCode = ticketCode ?? reference;

  factory StatusPopupContent.of(ServiceRequest request, StatusPopupKind kind, {bool canApplyAgain = true}) {
    final ref = request.referenceNumber;
    final program = request.typeName.trim();
    final dokyu = request.category == ServiceCategory.dokyu;
    switch (kind) {
      case StatusPopupKind.verification:
        return StatusPopupContent(
          kind: kind,
          reference: ref,
          title: tr("We're checking your papers"),
          subtitle: '${tr('The office is now checking')} $ref. ${tr('No need to call or visit.')}',
          buttonLabel: tr('View request'),
        );
      case StatusPopupKind.approved:
        final abbr = _abbreviation(program);
        return StatusPopupContent(
          kind: kind,
          reference: ref,
          title: tr("It's official: approved!"),
          subtitle: program.isEmpty
              ? '$ref: ${tr('approved by the office.')}'
              : dokyu
              ? '${tr('The office approved your request for')} $program.'
              : '${tr('The office approved your application for')} $program.',
          buttonLabel: tr('View status'),
          paperLine: abbr == null ? ref : '$ref · $abbr',
        );
      case StatusPopupKind.release:
        final place = (request.pickup?.office ?? request.office).trim();
        return StatusPopupContent(
          kind: kind,
          reference: ref,
          title: tr('Ready to claim!'),
          subtitle: place.isEmpty
              ? tr('Bring a valid ID and your reference number when you claim it.')
              : '${tr('Bring a valid ID and your reference number to')} $place.',
          buttonLabel: tr('See where to claim it'),
          ticketLabel: 'YOUR REFERENCE',
          primary: StatusPopupPrimary.claimDetails,
        );
      case StatusPopupKind.released:
        final completed = request.status == TulongStatus.completed;
        return StatusPopupContent(
          kind: kind,
          reference: ref,
          title: completed ? tr("Completed. You're all set!") : tr("Released. You're all set!"),
          subtitle: completed
              ? (program.isEmpty ? tr('Your request is complete.') : '${tr('Completed for you:')} $program.')
              : (program.isEmpty ? tr('Your request was handed over to you.') : '${tr('Handed over to you:')} $program.'),
          buttonLabel: tr('Done'),
          ribbonText: completed ? 'COMPLETED' : 'RELEASED',
        );
      case StatusPopupKind.flagged:
        return _flagged(request);
      case StatusPopupKind.rejected:
        return _rejected(request, canApplyAgain: canApplyAgain);
    }
  }

  static StatusPopupContent _flagged(ServiceRequest request) {
    final flags = openFlags(request);
    final n = flags.length;
    final dokyu = request.category == ServiceCategory.dokyu;
    final others = {for (final a in request.attachments) a.documentTypeLabel.trim()}
      ..removeAll(flags.map((f) => f.requirementLabel.trim()))
      ..remove('');
    final first = n == 0 ? null : flags.first;
    final onHold = switch ((dokyu, n == 1)) {
      (true, true) => tr('Your request is on hold until you replace it.'),
      (true, false) => tr('Your request is on hold until you replace them.'),
      (false, true) => tr('Your application is on hold until you replace it.'),
      (false, false) => tr('Your application is on hold until you replace them.'),
    };
    String reasonOf(FlaggedRequirement f) => f.reason.trim();
    return StatusPopupContent(
      kind: StatusPopupKind.flagged,
      reference: request.referenceNumber,
      title: n == 1 ? tr('One document needs attention') : '$n ${tr('documents need attention')}',
      subtitle: others.isEmpty ? onHold : '$onHold ${tr('The rest are fine.')}',
      buttonLabel: n == 1 ? tr('Replace the flagged document') : tr('Replace the flagged documents'),
      primary: StatusPopupPrimary.replace,
      reasonHeading: first == null
          ? null
          : '${tr('Flagged by the office')} · ${n == 1 ? first.requirementLabel.trim() : '$n ${tr('documents')}'}',
      reasonLines: n == 1
          ? [if (reasonOf(first!).isNotEmpty) reasonOf(first)]
          : [
              for (final f in flags.take(2))
                reasonOf(f).isEmpty ? f.requirementLabel.trim() : '${f.requirementLabel.trim()}: ${reasonOf(f)}',
              if (n > 2) '+${n - 2} ${tr('more')}',
            ],
      checklist: checklistFor(request),
      focusFlaggedId: first?.id,
    );
  }

  static StatusPopupContent _rejected(ServiceRequest request, {required bool canApplyAgain}) {
    final dokyu = request.category == ServiceCategory.dokyu;
    final reason = request.adminRemarks?.trim() ?? '';
    final guidance = request.rejectionGuidance?.trim() ?? '';
    return StatusPopupContent(
      kind: StatusPopupKind.rejected,
      reference: request.referenceNumber,
      title: dokyu ? tr("Your request wasn't approved") : tr("Your application wasn't approved"),
      subtitle: !canApplyAgain
          ? tr('Visit the office below for details.')
          : dokyu
          ? tr('You can submit a new request.')
          : tr('You can submit a new application.'),
      buttonLabel: canApplyAgain ? tr('Apply Again') : tr('View request'),
      primary: canApplyAgain ? StatusPopupPrimary.applyAgain : StatusPopupPrimary.close,
      reasonHeading: reason.isEmpty ? null : tr('Reason from the office'),
      reasonLines: [
        if (reason.isNotEmpty) reason,
        if (reason.isNotEmpty && guidance.isNotEmpty && guidance != reason) guidance,
      ],
      noteText: tr('Not approved'),
    );
  }
}

String? _abbreviation(String name) {
  final m = RegExp(r'\(([A-Z][A-Z0-9&-]{1,9})\)\s*$').firstMatch(name.trim());
  return m?[1];
}
