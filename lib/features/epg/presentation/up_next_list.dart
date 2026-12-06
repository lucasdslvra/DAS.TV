import 'package:material_ui/material_ui.dart';

import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/programme.dart';
import 'programme_labels.dart';

/// Programmes suivants d'une chaîne (« Ensuite sur Canal Nord », PC-05) :
/// titre, puis une ligne par programme (heure, titre, catégorie et durée)
/// sur une carte `surface-1`.
class UpNextList extends StatelessWidget {
  const UpNextList({
    super.key,
    required this.channelName,
    required this.programmes,
  });

  final String channelName;
  final List<Programme> programmes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final colors = verre.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.programmeNextOn(channelName),
            style: verre.text.headline,
          ),
        ),
        SizedBox(height: verre.space.s3),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface1,
            borderRadius: BorderRadius.circular(verre.radius.lg),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, programme) in programmes.indexed)
                Container(
                  constraints: const BoxConstraints(
                    minHeight: VerreMetrics.settingsRowMinHeight,
                  ),
                  padding: VerreMetrics.settingsRowPadding,
                  decoration: BoxDecoration(
                    border: index == programmes.length - 1
                        ? null
                        : Border(
                            bottom: BorderSide(
                              color: colors.separator,
                              width: VerreMetrics.separatorWidth,
                            ),
                          ),
                  ),
                  child: _UpNextRow(programme: programme),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpNextRow extends StatelessWidget {
  const _UpNextRow({required this.programme});

  final Programme programme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final colors = verre.colors;
    return Row(
      children: [
        SizedBox(
          width: VerreMetrics.upNextTimeWidth,
          child: Text(
            programmeTime(l10n, programme.start),
            style: verre.text.callout.tabular.copyWith(
              color: colors.textTertiary,
            ),
          ),
        ),
        const SizedBox(width: VerreMetrics.settingsRowGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                programme.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: verre.text.body.copyWith(
                  fontSize: VerreMetrics.settingsRowFontSize,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: VerreMetrics.settingsLabelGap),
              Text(
                programmeDetails(l10n, programme),
                style: verre.text.footnote.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
