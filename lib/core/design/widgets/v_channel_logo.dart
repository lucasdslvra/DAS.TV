import 'package:material_ui/material_ui.dart';

import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_metrics.dart';

/// Tailles de la fiche Logo de chaîne.
enum VChannelLogoSize {
  /// 32 px (`--xs`).
  extraSmall,

  /// 40 px (`--sm`).
  small,

  /// 52 px.
  regular,

  /// 72 px (`--lg`).
  large,
}

/// Tuile carrée qui encadre le logo d'une chaîne, ou ses initiales à défaut
/// (fiche Logo de chaîne).
///
/// Le logo est centré avec 15 % de marge, jamais recadré ; les initiales
/// restent affichées pendant le chargement et si le logo est indisponible.
///
/// Sur TV (`.v-tv .v-logo`, `--sm`) : 72 px (56 px en petit), comme le veut
/// `bundle.css`, qui ramène toutes les autres tailles à 72 px.
class VChannelLogo extends StatelessWidget {
  const VChannelLogo({
    super.key,
    required this.name,
    this.image,
    this.size = VChannelLogoSize.regular,
    this.light = false,
  });

  /// Nom de la chaîne, pour les initiales.
  final String name;

  /// Logo (`tvg-logo`), chargé à l'affichage ; `null` = initiales.
  final ImageProvider? image;
  final VChannelLogoSize size;

  /// Fond blanc inversé, pour les logos sombres (`--light`).
  final bool light;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    final tv = FormFactor.of(context) == FormFactor.tv;
    final (dimension, radius, fontSize) = switch (size) {
      VChannelLogoSize.small when tv => (
        VerreMetrics.logoSizeSmTv,
        VerreMetrics.logoRadiusSmTv,
        VerreMetrics.logoFontSizeSmTv,
      ),
      _ when tv => (
        VerreMetrics.logoSizeTv,
        VerreMetrics.logoRadiusTv,
        VerreMetrics.logoFontSizeTv,
      ),
      VChannelLogoSize.extraSmall => (
        VerreMetrics.logoSizeXs,
        VerreMetrics.logoRadiusXs,
        VerreMetrics.logoFontSizeXs,
      ),
      VChannelLogoSize.small => (
        VerreMetrics.logoSizeSm,
        verre.radius.sm,
        VerreMetrics.logoFontSizeSm,
      ),
      VChannelLogoSize.regular => (
        VerreMetrics.logoSize,
        verre.radius.md,
        VerreMetrics.logoFontSize,
      ),
      VChannelLogoSize.large => (
        VerreMetrics.logoSizeLg,
        VerreMetrics.logoRadiusLg,
        VerreMetrics.logoFontSizeLg,
      ),
    };
    final foreground = light ? colors.inverseText : colors.textPrimary;
    final initials = Center(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            channelInitials(name),
            maxLines: 1,
            style: verre.text.caption.copyWith(
              fontSize: fontSize,
              fontWeight: VerreMetrics.logoWeight,
              letterSpacing: fontSize * VerreMetrics.logoLetterSpacingEm,
              color: foreground,
            ),
          ),
        ),
      ),
    );

    Widget content = initials;
    final image = this.image;
    if (image != null) {
      final inset = dimension * VerreMetrics.logoImageInset;
      final pixels =
          ((dimension - 2 * inset) * MediaQuery.devicePixelRatioOf(context))
              .round();
      content = Padding(
        padding: EdgeInsets.all(inset),
        child: Image(
          image: ResizeImage(
            image,
            width: pixels,
            policy: ResizeImagePolicy.fit,
            allowUpscaling: false,
          ),
          fit: BoxFit.contain,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          frameBuilder: (context, child, frame, synchronous) =>
              frame == null && !synchronous ? initials : child,
          errorBuilder: (context, error, stackTrace) => initials,
        ),
      );
    }

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: dimension,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: light ? colors.inverseBg : colors.surface1,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Logo d'une chaîne dans une grande surface (tuile, hero et carte vedette
/// sans image ; fiches Tuile de chaîne, Hero, Carte vedette) : le logo entier, centré avec une marge de [inset], jamais
/// recadré ; à défaut, le nom de la chaîne écrit en gros, comme les logos
/// texte des maquettes.
///
/// Le nom reste affiché pendant le chargement et si le logo est
/// indisponible. Purement décoratif : le nom est annoncé par le composant
/// qui l'entoure.
class VChannelLogoArt extends StatelessWidget {
  const VChannelLogoArt({
    super.key,
    required this.name,
    required this.fontSize,
    this.image,
    this.color,
    this.inset = VerreMetrics.channelTileArtInset,
  });

  final String name;
  final ImageProvider? image;

  /// Taille du nom écrit, réduite si le nom est trop long.
  final double fontSize;

  /// Couleur du nom ; `text-primary` par défaut.
  final Color? color;

  /// Marge autour du logo, en part de chaque côté.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final padding = EdgeInsets.symmetric(
            horizontal: width.isFinite ? width * inset : 0,
            vertical: height.isFinite ? height * inset : 0,
          );
          final label = Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                maxLines: 1,
                // Le nom suit la taille de la surface, pas le réglage du
                // texte agrandi : il est réduit pour tenir.
                textScaler: TextScaler.noScaling,
                style: verre.text.title1.copyWith(
                  fontSize: fontSize,
                  fontWeight: VerreMetrics.channelTileArtWeight,
                  letterSpacing:
                      fontSize * VerreMetrics.channelTileArtLetterSpacingEm,
                  color: color ?? verre.colors.textPrimary,
                ),
              ),
            ),
          );
          final image = this.image;
          if (image == null || !width.isFinite || !height.isFinite) {
            return Padding(padding: padding, child: label);
          }
          final ratio = MediaQuery.devicePixelRatioOf(context);
          return Padding(
            padding: padding,
            child: Image(
              image: ResizeImage(
                image,
                width: (padding.deflateSize(constraints.biggest).width * ratio)
                    .round()
                    .clamp(1, 4096),
                policy: ResizeImagePolicy.fit,
                allowUpscaling: false,
              ),
              fit: BoxFit.contain,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              frameBuilder: (context, child, frame, synchronous) =>
                  frame == null && !synchronous ? label : child,
              errorBuilder: (context, error, stackTrace) => label,
            ),
          );
        },
      ),
    );
  }
}

final RegExp _words = RegExp(r'[\p{L}\p{N}][\p{L}\p{N}+]*', unicode: true);
final RegExp _upperOrDigits = RegExp(r'^[\p{Lu}\p{N}+]+$', unicode: true);

/// Initiales d'une chaîne (`.v-logo`), 3 caractères au plus.
///
/// Un mot en capitales ou en chiffres est gardé entier (« Découverte HD »
/// → « DHD », « Musique 24 » → « M24 ») ; des autres mots, la première
/// lettre (« Canal Nord » → « CN »). Un seul mot : ses deux premières
/// lettres (« Méridien » → « Mé »).
String channelInitials(String name) {
  final words = _words.allMatches(name).map((m) => m.group(0)!).toList();
  if (words.isEmpty) return name.trim().isEmpty ? '' : name.trim()[0];
  if (words.length == 1) {
    final word = words.single;
    return _upperOrDigits.hasMatch(word) ? _take(word, 3) : _take(word, 2);
  }
  final buffer = StringBuffer();
  for (final word in words) {
    buffer.write(
      _upperOrDigits.hasMatch(word)
          ? word
          : String.fromCharCode(word.runes.first).toUpperCase(),
    );
  }
  return _take(buffer.toString(), 3);
}

String _take(String text, int count) {
  final runes = text.runes.toList();
  return String.fromCharCodes(runes.take(count));
}
