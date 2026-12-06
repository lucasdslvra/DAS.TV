import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_empty_state.dart';
import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/design/widgets/v_mobile_header.dart';
import '../../../core/design/widgets/v_settings_group.dart';
import '../../../core/design/widgets/v_toast.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_log.dart';
import '../../../core/utils/app_version.dart';
import '../domain/crash_report.dart';
import 'settings_providers.dart';

/// Longueur maximale de l'URL d'un ticket GitHub pré-rempli : au-delà, les
/// navigateurs et GitHub la refusent.
const int githubIssueUrlMaxLength = 8000;

/// Ticket GitHub pré-rempli pour [report] (ADR 0005), que l'utilisateur
/// relit et envoie lui-même. Le rapport est tronqué pour que l'URL tienne
/// dans [githubIssueUrlMaxLength] caractères.
Uri githubIssueUrl(CrashReport report) {
  final summary = report.summary.length > 80
      ? '${report.summary.substring(0, 80)}…'
      : report.summary;
  Uri build(String text) => Uri.parse('$githubRepositoryUrl/issues/new')
      .replace(
        queryParameters: {
          'title': 'Crash: $summary',
          'body':
              'What were you doing when dastv crashed?\n\n\n'
              '<details><summary>Crash report</summary>\n\n'
              '```\n$text\n```\n</details>\n',
        },
      );
  var text = report.text.trimRight();
  var url = build(text);
  while (url.toString().length > githubIssueUrlMaxLength && text.isNotEmpty) {
    // Le texte encodé grossit selon les caractères : on retire par paliers.
    final excess = url.toString().length - githubIssueUrlMaxLength;
    final keep = text.length - (excess ~/ 3 + 16);
    text = keep <= 0 ? '' : text.substring(0, keep);
    url = build('$text\n…');
  }
  return url;
}

/// Rapports de plantage enregistrés (ADR 0005), sans maquette : la liste,
/// et pour chacun un dialogue qui montre le rapport, le copie ou le signale
/// sur GitHub dans un ticket pré-rempli. L'app n'envoie rien d'elle-même.
class CrashReportsScreen extends ConsumerWidget {
  const CrashReportsScreen({super.key, required this.onClose, this.topBar});

  /// Retour aux Réglages.
  final VoidCallback onClose;

  /// Barre du haut PC (navigation principale).
  final Widget? topBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final reports = ref.watch(crashReportsProvider);
    final dates = DateFormat.yMMMd(l10n.localeName).add_Hm();

    final list = reports.value ?? const <CrashReport>[];
    final Widget body;
    if (reports.isLoading && !reports.hasValue) {
      body = const SizedBox.shrink();
    } else if (list.isEmpty) {
      body = Padding(
        padding: EdgeInsets.only(top: verre.space.s10),
        child: VEmptyState(
          icon: VIcons.info,
          title: l10n.crashReportsEmptyTitle,
          text: l10n.crashReportsEmptyText,
        ),
      );
    } else {
      body = VSettingsGroup(
        footer: l10n.crashReportsNote,
        children: [
          for (final report in list)
            VSettingsRow.link(
              label: dates.format(report.createdAt.toLocal()),
              subtitle: report.summary,
              onPressed: () => _open(context, ref, report),
            ),
        ],
      );
    }

    final title = Semantics(
      header: true,
      child: Text(l10n.crashReportsTitle, style: verre.text.title1),
    );

    if (mobile) {
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VMobileHeader.navbar(
              leading: VIconButton(
                icon: VIcons.left,
                semanticLabel: l10n.actionBack,
                variant: VIconButtonVariant.solid,
                size: VIconButtonSize.small,
                onPressed: onClose,
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  verre.space.s5,
                  verre.space.s2,
                  verre.space.s5,
                  verre.space.s8 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  title,
                  const SizedBox(height: VerreMetrics.settingsSectionGapMobile),
                  body,
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?topBar,
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                verre.space.s6,
                verre.space.s12,
                verre.space.s6,
                verre.space.s16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: VerreMetrics.welcomeMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          VIconButton(
                            icon: VIcons.left,
                            semanticLabel: l10n.actionBack,
                            variant: VIconButtonVariant.solid,
                            onPressed: onClose,
                          ),
                          SizedBox(width: verre.space.s4),
                          Expanded(child: title),
                        ],
                      ),
                      const SizedBox(height: VerreMetrics.settingsSectionGap),
                      body,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    CrashReport report,
  ) async {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final action = await showVDialog<_ReportAction>(
      context,
      title: l10n.crashReportTitle,
      content: (dialogContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(dialogContext).height / 3,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: verre.colors.surface1,
            borderRadius: BorderRadius.circular(verre.radius.md),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(verre.space.s3),
            child: SelectableText(
              report.text,
              style: verre.text.caption.copyWith(
                fontWeight: FontWeight.normal,
                color: verre.colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
      actions: [
        VDialogAction(
          label: l10n.crashReportGitHub,
          value: _ReportAction.github,
          variant: VButtonVariant.primary,
        ),
        VDialogAction(label: l10n.crashReportCopy, value: _ReportAction.copy),
        VDialogAction(
          label: l10n.crashReportClose,
          value: _ReportAction.close,
          autofocus: true,
        ),
      ],
    );
    if (!context.mounted) return;
    switch (action) {
      case _ReportAction.copy:
        await Clipboard.setData(ClipboardData(text: report.text));
        if (context.mounted) {
          showVToast(context, message: l10n.crashReportCopied);
        }
      case _ReportAction.github:
        var opened = false;
        try {
          opened = await ref.read(urlOpenerProvider)(githubIssueUrl(report));
        } on Object catch (error) {
          AppLog.warning('Navigateur indisponible', error: error);
        }
        if (!opened && context.mounted) {
          showVToast(
            context,
            message: l10n.crashReportOpenFailed,
            tone: VToastTone.error,
          );
        }
      case _ReportAction.close || null:
        break;
    }
  }
}

enum _ReportAction { github, copy, close }
