import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/layout/form_factor.dart';
import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/design/widgets/v_dialog.dart';
import '../../../core/design/widgets/v_field.dart';
import '../../../core/design/widgets/v_settings_group.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/default_guide.dart';
import '../domain/epg_importer.dart';
import 'default_guide_controller.dart';
import 'epg_providers.dart';

/// État du guide par défaut en quelques mots : mise à jour en cours, en
/// attente du Wi-Fi, échec, ou « Mise à jour il y a 3 h · 1 234
/// programmes ».
String defaultGuideStatusLabel(
  AppLocalizations l10n,
  DefaultGuideState state,
  DateTime now,
) {
  if (state.updating) {
    final progress = state.progress;
    return progress == null
        ? l10n.defaultGuideUpdatingUnknown
        : l10n.defaultGuideUpdating(
            NumberFormat.percentPattern(l10n.localeName).format(progress),
          );
  }
  if (state.waitingForWifi) return l10n.defaultGuideWaitingWifi;
  final status = state.status;
  if (status.failure case final failure?) {
    return switch (failure) {
      EpgImportFailure.download => l10n.defaultGuideFailedDownload,
      EpgImportFailure.invalid => l10n.defaultGuideFailedInvalid,
      EpgImportFailure.storage => l10n.defaultGuideFailedStorage,
      EpgImportFailure.unreadable => l10n.defaultGuideFailed,
    };
  }
  final updatedAt = status.updatedAt;
  if (updatedAt == null) return l10n.defaultGuideNever;
  final age = now.toUtc().difference(updatedAt.toUtc());
  final updated = age.inMinutes < 1
      ? l10n.sourceUpdatedJustNow
      : age.inHours < 1
      ? l10n.sourceUpdatedMinutes(age.inMinutes)
      : age.inDays < 1
      ? l10n.sourceUpdatedHours(age.inHours)
      : l10n.sourceUpdatedDays(age.inDays);
  final count = status.programmeCount;
  return count == null
      ? updated
      : '$updated · ${l10n.defaultGuideProgrammes(count)}';
}

/// Réglages du guide par défaut (Réglages › Guide des programmes) :
/// accord, adresse, données mobiles (téléphone), mise à jour immédiate.
Future<void> showDefaultGuideSettings(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showVDialog<void>(
    context,
    title: l10n.settingsGuide,
    text: l10n.defaultGuideText,
    content: (_) => const DefaultGuideSettingsPanel(),
    actions: [VDialogAction(label: l10n.actionClose, value: null)],
  );
}

/// « Ajouter le guide par défaut ? », proposé une seule fois après l'ajout
/// d'une source. Rien n'est téléchargé sans « Activer ».
Future<void> offerDefaultGuide(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final controller = ref.read(defaultGuideControllerProvider.notifier);
  final accepted = await showVDialog<bool>(
    context,
    title: l10n.defaultGuideOfferTitle,
    text: l10n.defaultGuideOfferText,
    actions: [
      VDialogAction(
        label: l10n.defaultGuideOfferAccept,
        value: true,
        variant: VButtonVariant.primary,
      ),
      VDialogAction(
        label: l10n.defaultGuideOfferLater,
        value: false,
        autofocus: true,
      ),
    ],
  );
  if (accepted ?? false) {
    await controller.enable();
  } else {
    await controller.decline();
  }
}

/// Contenu du dialogue des réglages du guide par défaut.
class DefaultGuideSettingsPanel extends ConsumerStatefulWidget {
  const DefaultGuideSettingsPanel({super.key});

  @override
  ConsumerState<DefaultGuideSettingsPanel> createState() =>
      _DefaultGuideSettingsPanelState();
}

class _DefaultGuideSettingsPanelState
    extends ConsumerState<DefaultGuideSettingsPanel> {
  late final DefaultGuideController _controller = ref.read(
    defaultGuideControllerProvider.notifier,
  );
  late final TextEditingController _url = TextEditingController(
    text: ref.read(defaultGuideControllerProvider).status.url,
  );

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    // Adresse modifiée sans Entrée : gardée à la fermeture du dialogue.
    _controller.setUrl(_url.text);
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final mobile = FormFactor.of(context) == FormFactor.mobile;
    final state = ref.watch(defaultGuideControllerProvider);
    final status = state.status;
    final now = ref.watch(clockProvider)();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        VSettingsGroup(
          children: [
            VSettingsRow.toggle(
              label: l10n.defaultGuideTitle,
              subtitle: l10n.defaultGuideToggleSubtitle,
              toggled: status.enabled,
              onChanged: (enabled) =>
                  enabled ? _controller.enable() : _controller.disable(),
            ),
            if (status.enabled && mobile)
              VSettingsRow.toggle(
                label: l10n.defaultGuideMobileData,
                subtitle: l10n.defaultGuideMobileDataSubtitle,
                toggled: status.mobileData,
                onChanged: _controller.setMobileData,
              ),
            if (status.enabled)
              VSettingsRow.action(
                label: l10n.defaultGuideUpdateNow,
                subtitle: defaultGuideStatusLabel(l10n, state, now),
                onPressed: state.updating ? null : _controller.updateNow,
              ),
          ],
        ),
        SizedBox(height: verre.space.s4),
        VField(
          label: l10n.defaultGuideUrl,
          controller: _url,
          placeholder: defaultGuideUrl,
          hint: l10n.defaultGuideUrlHint,
          keyboardType: TextInputType.url,
          autocorrect: false,
          onSubmitted: _controller.setUrl,
        ),
      ],
    );
  }
}
