import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../layout/form_factor.dart';
import '../theme/verre_context.dart';
import '../theme/verre_theme_data.dart';
import '../widgets/v_button.dart';
import '../widgets/v_focusable.dart';
import '../widgets/v_icon.dart';
import '../widgets/v_icon_button.dart';
import '../widgets/v_nav_pill.dart';
import '../widgets/v_tab_bar.dart';
import 'gallery_sections.dart';

/// Largeur d'un téléphone de référence (maquettes mobiles, 390 pt).
const double _phoneWidth = 390;

/// Galerie des widgets Verre (route `/dev/gallery`, debug uniquement).
///
/// Montre chaque widget dans ses variantes, tailles et états ; bascules pour
/// le thème, le texte à 200 % et le format d'écran.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  Brightness _brightness = Brightness.dark;
  bool _largeText = false;
  FormFactor? _formFactor;
  int _navIndex = 0;
  int _tabIndex = 1;

  @override
  Widget build(BuildContext context) {
    Widget page = Theme(
      data: buildVerreTheme(_brightness),
      child: Builder(builder: _buildPage),
    );
    if (_formFactor != null) {
      page = VerreLayout(formFactor: _formFactor!, child: page);
    }
    if (_largeText) {
      page = MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: page,
      );
    }
    return page;
  }

  Widget _buildPage(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final space = verre.space;
    final margin = FormFactor.of(context).pageMargin(space);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: margin, vertical: space.s8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.galleryTitle, style: verre.text.title1),
              SizedBox(height: space.s4),
              _controls(context, l10n),
              _Section(
                title: l10n.gallerySectionColors,
                child: const _ColorSwatches(),
              ),
              _Section(
                title: l10n.gallerySectionTypography,
                child: _TypographySamples(sample: l10n.gallerySampleTypography),
              ),
              _Section(
                title: l10n.gallerySectionButton,
                child: _ButtonSamples(l10n: l10n),
              ),
              _Section(
                title: l10n.gallerySectionIconButton,
                child: _IconButtonSamples(l10n: l10n),
              ),
              _Section(
                title: l10n.gallerySectionNavPill,
                child: _navSamples(context, l10n),
              ),
              _Section(
                title: l10n.gallerySectionTabBar,
                child: _tabSamples(l10n),
              ),
              _Section(
                title: l10n.gallerySectionMobileHeader,
                child: const GalleryMobileHeaderSamples(),
              ),
              _Section(
                title: l10n.gallerySectionChips,
                child: const GalleryChipsSamples(),
              ),
              _Section(
                title: l10n.gallerySectionField,
                child: const GalleryFieldSamples(),
              ),
              _Section(
                title: l10n.gallerySectionSearch,
                child: const GallerySearchSamples(),
              ),
              _Section(
                title: l10n.gallerySectionEmptyState,
                child: const GalleryEmptyStateSamples(),
              ),
              _Section(
                title: l10n.gallerySectionProgress,
                child: const GalleryProgressSamples(),
              ),
              _Section(
                title: l10n.gallerySectionToast,
                child: const GalleryToastSamples(),
              ),
              _Section(
                title: l10n.gallerySectionChannelLogo,
                child: const GalleryChannelLogoSamples(),
              ),
              _Section(
                title: l10n.gallerySectionChannelRow,
                child: const GalleryChannelRowSamples(),
              ),
              _Section(
                title: l10n.gallerySectionEpg,
                child: const GalleryEpgSamples(),
              ),
              _Section(
                title: l10n.gallerySectionRail,
                child: const GalleryRailSamples(),
              ),
              _Section(
                title: l10n.gallerySectionPoster,
                child: const GalleryPosterSamples(),
              ),
              _Section(
                title: l10n.gallerySectionMediaCard,
                child: const GalleryMediaCardSamples(),
              ),
              _Section(
                title: l10n.gallerySectionEpisode,
                child: const GalleryEpisodeSamples(),
              ),
              _Section(
                title: l10n.gallerySectionHero,
                child: const GalleryHeroSamples(),
              ),
              _Section(
                title: l10n.gallerySectionFeatureCard,
                child: const GalleryFeatureCardSamples(),
              ),
              _Section(
                title: l10n.gallerySectionSourceCard,
                child: const GallerySourceCardSamples(),
              ),
              _Section(
                title: l10n.gallerySectionToggle,
                child: const GalleryToggleSamples(),
              ),
              _Section(
                title: l10n.gallerySectionDialog,
                child: const GalleryDialogSamples(),
              ),
              _Section(
                title: l10n.gallerySectionSettingsGroup,
                child: const GallerySettingsGroupSamples(),
              ),
              _Section(
                title: l10n.gallerySectionBadge,
                child: const GalleryBadgeSamples(),
              ),
              _Section(
                title: l10n.gallerySectionOptionsPanel,
                child: const GalleryOptionsPanelSamples(),
              ),
              _Section(
                title: l10n.gallerySectionPlayerControls,
                child: const GalleryPlayerControlsSamples(),
              ),
              _Section(
                title: l10n.gallerySectionVodScrubber,
                child: const GalleryVodScrubberSamples(),
              ),
              _Section(
                title: l10n.gallerySectionUpNext,
                child: const GalleryUpNextSamples(),
              ),
              _Section(
                title: l10n.gallerySectionTvFocus,
                child: const GalleryTvFocusSamples(),
              ),
              _Section(
                title: l10n.gallerySectionTvPairing,
                child: const GalleryTvPairingSamples(),
              ),
              _Section(
                title: l10n.gallerySectionTvKeyboard,
                child: const GalleryTvKeyboardSamples(),
              ),
              _Section(
                title: l10n.gallerySectionTvChannelPanel,
                child: const GalleryTvChannelPanelSamples(),
              ),
              _Section(
                title: l10n.gallerySectionIcons,
                child: const _IconGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, AppLocalizations l10n) {
    final space = context.verre.space;
    VButton toggle(String label, bool active, VoidCallback onPressed) =>
        VButton(
          label: label,
          size: VButtonSize.small,
          variant: active ? VButtonVariant.primary : VButtonVariant.plain,
          onPressed: onPressed,
        );

    return FocusTraversalGroup(
      child: Wrap(
        spacing: space.s2,
        runSpacing: space.s2,
        children: [
          toggle(
            l10n.galleryThemeDark,
            _brightness == Brightness.dark,
            () => setState(() => _brightness = Brightness.dark),
          ),
          toggle(
            l10n.galleryThemeLight,
            _brightness == Brightness.light,
            () => setState(() => _brightness = Brightness.light),
          ),
          toggle(
            l10n.galleryTextLarge,
            _largeText,
            () => setState(() => _largeText = !_largeText),
          ),
          for (final (label, value) in [
            (l10n.galleryFormAuto, null),
            (l10n.galleryFormMobile, FormFactor.mobile),
            (l10n.galleryFormDesktop, FormFactor.desktop),
            (l10n.galleryFormTv, FormFactor.tv),
          ])
            toggle(
              label,
              _formFactor == value,
              () => setState(() => _formFactor = value),
            ),
        ],
      ),
    );
  }

  Widget _navSamples(BuildContext context, AppLocalizations l10n) {
    final space = context.verre.space;
    final nav = VNavPill(
      semanticLabel: l10n.navMain,
      items: [
        l10n.navHome,
        l10n.navLive,
        l10n.navGuide,
        l10n.navMovies,
        l10n.navSeries,
      ],
      selectedIndex: _navIndex,
      onSelected: (index) => setState(() => _navIndex = index),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        nav,
        SizedBox(height: space.s6),
        VTopBar(
          brand: VBrand(name: l10n.appTitle),
          navigation: nav,
          actions: [
            VIconButton(
              icon: VIcons.search,
              semanticLabel: l10n.actionSearch,
              onPressed: () {},
            ),
            VIconButton(
              icon: VIcons.settings,
              semanticLabel: l10n.actionSettings,
              onPressed: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _tabSamples(AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: math.min(constraints.maxWidth, _phoneWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: VTabBar.sideInset(context)),
          child: VTabBar(
            semanticLabel: l10n.navMain,
            items: [
              VTabItem(icon: VIcons.home, label: l10n.navHome),
              VTabItem(icon: VIcons.live, label: l10n.navLive),
              VTabItem(icon: VIcons.guide, label: l10n.navGuide),
              VTabItem(icon: VIcons.film, label: l10n.navLibrary),
            ],
            selectedIndex: _tabIndex,
            onSelected: (index) => setState(() => _tabIndex = index),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Padding(
      padding: EdgeInsets.only(top: verre.space.s10),
      child: FocusTraversalGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: verre.text.title3),
            ),
            SizedBox(height: verre.space.s4),
            child,
          ],
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Padding(
      padding: EdgeInsets.only(top: verre.space.s4, bottom: verre.space.s3),
      child: Text(
        text,
        style: verre.text.footnote.copyWith(color: verre.colors.textSecondary),
      ),
    );
  }
}

/// Fond « image » pour montrer le verre : dégradé de couleurs de signal.
class _MediaBackdrop extends StatelessWidget {
  const _MediaBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    final colors = verre.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(verre.radius.lg),
        gradient: LinearGradient(
          colors: [colors.accent, colors.live, colors.warning],
        ),
      ),
      child: Padding(padding: EdgeInsets.all(verre.space.s6), child: child),
    );
  }
}

class _ColorSwatches extends StatelessWidget {
  const _ColorSwatches();

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Wrap(
      spacing: verre.space.s4,
      runSpacing: verre.space.s4,
      children: [
        for (final MapEntry(key: name, value: color)
            in verre.colors.byName.entries)
          SizedBox(
            width: verre.space.s16 * 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(verre.radius.md),
                    border: Border.all(color: verre.colors.separator),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: verre.space.s12,
                  ),
                ),
                SizedBox(height: verre.space.s1),
                Text(
                  name,
                  style: verre.text.caption.copyWith(
                    color: verre.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TypographySamples extends StatelessWidget {
  const _TypographySamples({required this.sample});

  final String sample;

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: name, value: style)
            in verre.text.byName.entries) ...[
          Text(
            name,
            style: verre.text.caption.copyWith(
              color: verre.colors.textTertiary,
            ),
          ),
          Text(sample, style: style),
          SizedBox(height: verre.space.s3),
        ],
      ],
    );
  }
}

class _ButtonSamples extends StatelessWidget {
  const _ButtonSamples({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final space = context.verre.space;
    void noop() {}
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Subtitle(l10n.galleryVariants),
        Wrap(
          spacing: space.s3,
          runSpacing: space.s3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            VButton(
              label: l10n.gallerySampleWatch,
              icon: VIcons.play,
              onPressed: noop,
            ),
            VButton(
              label: l10n.gallerySampleFromStart,
              variant: VButtonVariant.plain,
              onPressed: noop,
            ),
            VButton(
              label: l10n.gallerySampleDeleteSource,
              variant: VButtonVariant.danger,
              icon: VIcons.trash,
              onPressed: noop,
            ),
            VButton(
              label: l10n.gallerySampleUseXtream,
              variant: VButtonVariant.link,
              onPressed: noop,
            ),
          ],
        ),
        SizedBox(height: space.s3),
        _MediaBackdrop(
          child: Wrap(
            spacing: space.s3,
            runSpacing: space.s3,
            children: [
              VButton(
                label: l10n.gallerySampleWatch,
                icon: VIcons.play,
                onPressed: noop,
              ),
              VButton(
                label: l10n.gallerySampleFromStart,
                variant: VButtonVariant.glass,
                onPressed: noop,
              ),
            ],
          ),
        ),
        _Subtitle(l10n.gallerySizes),
        Wrap(
          spacing: space.s3,
          runSpacing: space.s3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            VButton(label: l10n.gallerySampleWatch, onPressed: noop),
            VButton(
              label: l10n.gallerySampleCancel,
              variant: VButtonVariant.plain,
              size: VButtonSize.small,
              onPressed: noop,
            ),
          ],
        ),
        SizedBox(height: space.s3),
        VButton(
          label: l10n.gallerySampleAddSource,
          icon: VIcons.plus,
          block: true,
          onPressed: noop,
        ),
        _Subtitle(l10n.galleryStates),
        Wrap(
          spacing: space.s3,
          runSpacing: space.s3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            VFocusPreview(
              child: VButton(label: l10n.galleryStateFocused, onPressed: noop),
            ),
            VFocusPreview(
              child: VButton(
                label: l10n.galleryStateFocused,
                variant: VButtonVariant.plain,
                onPressed: noop,
              ),
            ),
            VButton(
              label: l10n.galleryStateDisabled,
              size: VButtonSize.small,
              onPressed: null,
            ),
          ],
        ),
      ],
    );
  }
}

class _IconButtonSamples extends StatelessWidget {
  const _IconButtonSamples({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final space = context.verre.space;
    void noop() {}
    Widget row(List<Widget> children) => Wrap(
      spacing: space.s3,
      runSpacing: space.s3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Subtitle(l10n.galleryVariants),
        _MediaBackdrop(
          child: row([
            VIconButton(
              icon: VIcons.heart,
              semanticLabel: l10n.actionAddFavorite,
              onPressed: noop,
            ),
            VIconButton(
              icon: VIcons.search,
              semanticLabel: l10n.actionSearch,
              variant: VIconButtonVariant.solid,
              onPressed: noop,
            ),
            VIconButton(
              icon: VIcons.pause,
              semanticLabel: l10n.actionPause,
              variant: VIconButtonVariant.primary,
              onPressed: noop,
            ),
          ]),
        ),
        _Subtitle(l10n.gallerySizes),
        row([
          for (final size in VIconButtonSize.values)
            VIconButton(
              icon: VIcons.close,
              semanticLabel: l10n.actionClosePlayer,
              variant: VIconButtonVariant.solid,
              size: size,
              onPressed: noop,
            ),
        ]),
        _Subtitle(l10n.galleryStates),
        row([
          VFocusPreview(
            child: VIconButton(
              icon: VIcons.settings,
              semanticLabel: l10n.actionSettings,
              variant: VIconButtonVariant.solid,
              onPressed: noop,
            ),
          ),
          VIconButton(
            icon: VIcons.settings,
            semanticLabel: l10n.actionSettings,
            variant: VIconButtonVariant.solid,
            onPressed: null,
          ),
        ]),
      ],
    );
  }
}

class _IconGrid extends StatelessWidget {
  const _IconGrid();

  @override
  Widget build(BuildContext context) {
    final verre = context.verre;
    return Wrap(
      spacing: verre.space.s2,
      runSpacing: verre.space.s4,
      children: [
        for (final icon in VIcons.values)
          SizedBox(
            width: verre.space.s16 + verre.space.s3,
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: verre.colors.surface1,
                    borderRadius: BorderRadius.circular(verre.radius.md),
                  ),
                  child: SizedBox.square(
                    dimension: verre.space.s12,
                    child: Center(child: VIcon(icon, size: VIcon.lg)),
                  ),
                ),
                SizedBox(height: verre.space.s2),
                Text(
                  icon.name,
                  style: verre.text.caption.copyWith(
                    color: verre.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
