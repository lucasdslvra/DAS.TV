import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../widgets/v_button.dart';
import '../widgets/v_channel_logo.dart';
import '../widgets/v_channel_row.dart';
import '../widgets/v_chips.dart';
import '../widgets/v_field.dart';
import '../widgets/v_icon.dart';
import '../widgets/v_icon_button.dart';
import '../widgets/v_mobile_header.dart';
import '../widgets/v_progress.dart';
import '../widgets/v_toast.dart';

/// Noms fictifs de la charte : aucun nom de chaîne réel.
const List<String> _sampleChannels = [
  'Canal Nord',
  'Atlas Info',
  'Découverte HD',
  'Horizon Sport',
];

/// Largeur d'un téléphone de référence (maquettes mobiles, 390 pt).
const double _phoneWidth = 390;

Widget _labelled(BuildContext context, String label, Widget child) {
  final verre = context.verre;
  return Padding(
    padding: EdgeInsets.only(bottom: verre.space.s4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: verre.text.footnote.copyWith(
            color: verre.colors.textSecondary,
          ),
        ),
        SizedBox(height: verre.space.s2),
        child,
      ],
    ),
  );
}

/// Chips de groupe et contrôle segmenté (fiche Chips, US01).
class GalleryChipsSamples extends StatefulWidget {
  const GalleryChipsSamples({super.key});

  @override
  State<GalleryChipsSamples> createState() => _GalleryChipsSamplesState();
}

class _GalleryChipsSamplesState extends State<GalleryChipsSamples> {
  int _chip = 0;
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelled(
          context,
          l10n.galleryVariants,
          VChips(
            semanticLabel: l10n.channelsGroups,
            labels: [
              l10n.channelsAll,
              l10n.navLive,
              l10n.navGuide,
              l10n.channelsUngrouped,
            ],
            selectedIndex: _chip,
            onSelected: (index) => setState(() => _chip = index),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: VSegmented(
            semanticLabel: l10n.addSourceType,
            labels: [l10n.addSourceTypeM3u, l10n.addSourceTypeFile],
            selectedIndex: _segment,
            onSelected: (index) => setState(() => _segment = index),
          ),
        ),
      ],
    );
  }
}

/// Champ : repos, aide, erreur (fiche Champ, US01).
class GalleryFieldSamples extends StatelessWidget {
  const GalleryFieldSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VField(
            label: l10n.addSourceName,
            placeholder: 'playlist.example.test',
            hint: l10n.addSourceNameHint,
          ),
          SizedBox(height: space.s5),
          VField(
            label: l10n.addSourceUrl,
            placeholder: 'https://',
            error: l10n.errorNotM3uUrl,
          ),
          SizedBox(height: space.s5),
          VField(
            label: l10n.addSourceEpg,
            placeholder: l10n.addSourceEpgPlaceholder,
            enabled: false,
          ),
        ],
      ),
    );
  }
}

/// Barres de progression : tailles et couleurs (fiche Progression, US01).
class GalleryProgressSamples extends StatelessWidget {
  const GalleryProgressSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _labelled(context, l10n.gallerySizes, const VProgress(value: 0.38)),
          const VProgress(value: 0.5, size: VProgressSize.medium),
          SizedBox(height: space.s4),
          VProgress(
            value: 0.72,
            size: VProgressSize.large,
            tone: VProgressTone.accent,
            semanticLabel: l10n.importProgressLabel,
          ),
        ],
      ),
    );
  }
}

/// Toasts de succès et d'erreur (fiche Toast, US01).
class GalleryToastSamples extends StatelessWidget {
  const GalleryToastSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return Wrap(
      spacing: space.s4,
      runSpacing: space.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        VToast(
          message: [
            l10n.importDoneChannels(_sampleChannels.first, 1284),
            l10n.importDoneSkipped(3),
          ].join(' · '),
        ),
        VToast(message: l10n.errorUnreachable, tone: VToastTone.error),
        VButton(
          label: l10n.gallerySectionToast,
          size: VButtonSize.small,
          variant: VButtonVariant.plain,
          onPressed: () => showVToast(
            context,
            message: l10n.importDoneChannels(_sampleChannels[1], 24),
          ),
        ),
      ],
    );
  }
}

/// Logos : tailles, initiales, variante claire (fiche Logo de chaîne).
class GalleryChannelLogoSamples extends StatelessWidget {
  const GalleryChannelLogoSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.verre.space;
    return Wrap(
      spacing: space.s4,
      runSpacing: space.s4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final size in VChannelLogoSize.values)
          VChannelLogo(name: _sampleChannels[2], size: size),
        VChannelLogo(name: _sampleChannels[0], light: true),
        VChannelLogo(name: _sampleChannels[1]),
      ],
    );
  }
}

/// Lignes de chaîne : liste mobile et variante carte (fiche Ligne de
/// chaîne).
class GalleryChannelRowSamples extends StatelessWidget {
  const GalleryChannelRowSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final space = context.verre.space;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(constraints.maxWidth, 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < 3; i++)
              VChannelRow(
                name: _sampleChannels[i],
                logo: VChannelLogo(name: _sampleChannels[i]),
                showSeparator: i < 2,
                playing: i == 1,
                onPressed: () {},
              ),
            SizedBox(height: space.s4),
            VChannelRow(
              name: _sampleChannels[3],
              logo: VChannelLogo(name: _sampleChannels[3]),
              number: 12,
              subtitle: l10n.gallerySampleProgram,
              endTime: '21:30',
              progress: 0.51,
              card: true,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

/// En-têtes mobiles : grand titre et barre de second niveau (fiche En-tête
/// mobile).
class GalleryMobileHeaderSamples extends StatelessWidget {
  const GalleryMobileHeaderSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(constraints.maxWidth, _phoneWidth),
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: VerreLayout(
            formFactor: FormFactor.mobile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VMobileHeader(
                  title: l10n.navLive,
                  actions: [
                    VIconButton(
                      icon: VIcons.plus,
                      semanticLabel: l10n.actionAddSource,
                      variant: VIconButtonVariant.solid,
                      size: VIconButtonSize.small,
                      onPressed: () {},
                    ),
                  ],
                  bottom: [
                    VChips(
                      labels: [l10n.channelsAll, l10n.channelsUngrouped],
                      selectedIndex: 0,
                      onSelected: (_) {},
                    ),
                  ],
                ),
                VMobileHeader.navbar(
                  title: l10n.addSourceMobileTitle,
                  leading: VButton(
                    label: l10n.actionCancel,
                    variant: VButtonVariant.link,
                    onPressed: () {},
                  ),
                  trailing: VButton(
                    label: l10n.addSourceSubmit,
                    variant: VButtonVariant.link,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
