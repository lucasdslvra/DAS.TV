import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';

/// Disposition du bloc de jumelage.
enum VTvPairingLayout {
  /// Fiche Jumelage TV : QR code à gauche, textes à droite.
  row,

  /// TV-01 : QR code et titre, filet, puis adresse et code.
  column,
}

/// Ton du message d'état sous le bloc.
enum VTvPairingTone { neutral, warning }

/// Jumelage TV (fiche TvPairing, `.v-pair`) : QR code, adresse locale et
/// code à 6 chiffres, pour ajouter une source depuis un téléphone.
///
/// Le QR code est toujours sur fond blanc. Sans [qrData] (serveur arrêté ou
/// en démarrage), sa place reste marquée par un carré `surface-2`. Le
/// widget ne connaît pas le serveur : il affiche ce qu'on lui donne.
class VTvPairing extends StatelessWidget {
  const VTvPairing({
    super.key,
    required this.qrData,
    required this.qrSemanticLabel,
    required this.title,
    required this.text,
    this.addressIntro,
    this.address,
    this.codeIntro,
    this.code,
    this.codeSemanticLabel,
    this.status,
    this.statusTone = VTvPairingTone.neutral,
    this.action,
    this.layout = VTvPairingLayout.row,
  });

  /// Contenu du QR code : `http://<ip>:<port>/pair?t=<jeton>`.
  final String? qrData;
  final String qrSemanticLabel;
  final String title;
  final String text;

  /// « Ou ouvrez cette adresse… », au-dessus de [address].
  final String? addressIntro;

  /// Adresse en clair : `http://192.168.1.42:8080`.
  final String? address;

  /// « et entrez le code », au-dessus de [code].
  final String? codeIntro;

  /// Code affiché : « 482 913 ».
  final String? code;

  /// Code lu par les lecteurs d'écran.
  final String? codeSemanticLabel;

  /// Message d'état : téléphone connecté, réseau à vérifier, arrêt.
  final String? status;
  final VTvPairingTone statusTone;

  /// Action sous le message (Relancer).
  final Widget? action;
  final VTvPairingLayout layout;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final text = verre.text;
    final column = layout == VTvPairingLayout.column;
    final muted = colors.textSecondary;

    final qr = _QrBox(
      data: qrData,
      size: column ? VerreMetrics.pairColumnQrSize : VerreMetrics.pairQrSize,
      semanticLabel: qrSemanticLabel,
    );
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.tvTitle.copyWith(color: colors.textPrimary),
          ),
        ),
        SizedBox(
          height: column
              ? VerreMetrics.pairColumnTextGap
              : VerreMetrics.pairTextGap,
        ),
        Text(this.text, style: text.tvBody.copyWith(color: muted)),
      ],
    );

    final address = this.address;
    final code = this.code;
    final details = <Widget>[
      if (address != null) ...[
        if (addressIntro != null)
          Text(addressIntro!, style: text.tvCaption.copyWith(color: muted)),
        const SizedBox(height: VerreMetrics.pairAddressGap),
        Text(
          address,
          style: text.tvHeadline.copyWith(color: colors.textPrimary),
        ),
      ],
      if (code != null) ...[
        if (address != null) SizedBox(height: verre.space.s5),
        if (codeIntro != null)
          Text(codeIntro!, style: text.tvCaption.copyWith(color: muted)),
        const SizedBox(height: VerreMetrics.pairAddressGap),
        Semantics(
          label: codeSemanticLabel,
          excludeSemantics: codeSemanticLabel != null,
          child: Text(
            code,
            style: text.tvTitle.copyWith(
              color: colors.textPrimary,
              fontSize: VerreMetrics.pairCodeFontSize,
              fontWeight: VerreMetrics.pairCodeWeight,
              letterSpacing: VerreMetrics.pairCodeLetterSpacing,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ];
    final status = this.status;
    final footer = <Widget>[
      if (status != null)
        Semantics(
          liveRegion: true,
          child: Text(
            status,
            style: text.tvCaption.copyWith(
              color: statusTone == VTvPairingTone.warning
                  ? colors.warning
                  : muted,
            ),
          ),
        ),
      if (action != null) ...[
        if (status != null) SizedBox(height: verre.space.s5),
        action!,
      ],
    ];

    final Widget content;
    if (column) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              qr,
              const SizedBox(width: VerreMetrics.pairGap),
              Expanded(child: heading),
            ],
          ),
          const SizedBox(height: VerreMetrics.pairColumnGap),
          SizedBox(
            height: VerreMetrics.glassBorderWidth,
            width: double.infinity,
            child: ColoredBox(color: colors.separator),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: VerreMetrics.pairColumnGap),
            ...details,
          ],
          if (footer.isNotEmpty) ...[
            const SizedBox(height: VerreMetrics.pairColumnGap),
            ...footer,
          ],
        ],
      );
    } else {
      content = Row(
        children: [
          qr,
          const SizedBox(width: VerreMetrics.pairGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                heading,
                if (details.isNotEmpty) ...[
                  const SizedBox(height: VerreMetrics.pairTextGap),
                  ...details,
                ],
                if (footer.isNotEmpty) ...[
                  const SizedBox(height: VerreMetrics.pairTextGap),
                  ...footer,
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Container(
      width: column ? VerreMetrics.pairColumnWidth : null,
      padding: EdgeInsets.all(
        column ? VerreMetrics.pairColumnPadding : VerreMetrics.pairPadding,
      ),
      decoration: BoxDecoration(
        color: colors.surface1,
        borderRadius: BorderRadius.circular(VerreMetrics.pairRadius),
      ),
      child: content,
    );
  }
}

class _QrBox extends StatelessWidget {
  const _QrBox({
    required this.data,
    required this.size,
    required this.semanticLabel,
  });

  final String? data;
  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(VerreMetrics.pairQrPadding),
      decoration: BoxDecoration(
        color: data == null
            ? context.verre.colors.surface2
            : VerreMetrics.pairQrBackground,
        borderRadius: BorderRadius.circular(VerreMetrics.pairQrRadius),
      ),
      child: data == null
          ? null
          : QrImageView(
              data: data,
              padding: EdgeInsets.zero,
              backgroundColor: VerreMetrics.pairQrBackground,
              errorCorrectionLevel: QrErrorCorrectLevel.M,
              semanticsLabel: semanticLabel,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: VerreMetrics.pairQrForeground,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: VerreMetrics.pairQrForeground,
              ),
            ),
    );
  }
}
