import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/widgets/v_icon.dart';
import '../../../core/design/widgets/v_icon_button.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/channel.dart';
import 'channels_providers.dart';

/// Bouton cœur d'une chaîne (US03) : aperçu PC (PC-05) et transport du
/// lecteur (PC-11, et mobile par décision US03).
///
/// Cœur plein et « Retirer des favoris » quand la chaîne est favorite.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.channelKey,
    this.variant = VIconButtonVariant.glass,
    this.size = VIconButtonSize.regular,
    this.onToggled,
  });

  final ChannelKey channelKey;
  final VIconButtonVariant variant;
  final VIconButtonSize size;

  /// Appelé après un appui (le lecteur garde ses commandes affichées).
  final VoidCallback? onToggled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final favorite = ref.watch(isFavoriteProvider(channelKey));
    return VIconButton(
      icon: favorite ? VIcons.heartFill : VIcons.heart,
      semanticLabel: favorite
          ? l10n.actionRemoveFavorite
          : l10n.actionAddFavorite,
      variant: variant,
      size: size,
      onPressed: () {
        unawaited(
          ref
              .read(favoriteTogglerProvider)
              .set(channelKey, favorite: !favorite),
        );
        onToggled?.call();
      },
    );
  }
}
