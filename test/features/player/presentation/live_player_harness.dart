import 'dart:async';

import 'package:dastv/core/design/layout/form_factor.dart';
import 'package:dastv/features/channels/domain/channel.dart';
import 'package:dastv/features/player/presentation/live_player_controller.dart';
import 'package:dastv/features/player/presentation/live_player_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/verre_harness.dart';
import 'live_player_fakes.dart';

/// Taille des maquettes : MO-11 (paysage) et PC-11.
const Size mobileLandscape = Size(844, 390);
const Size desktopWindow = Size(1440, 810);

/// Affiche le lecteur sur `channels[index]`, lancée avant l'ouverture comme
/// le fait l'écran Direct. Renvoie le conteneur Riverpod de l'app.
Future<ProviderContainer> pumpLivePlayer(
  WidgetTester tester,
  ScreenTestBed bed, {
  FormFactor formFactor = FormFactor.mobile,
  List<Channel>? channels,
  int index = 0,
  VoidCallback? onClose,
  VoidCallback? onOpenGuide,
  double textScale = 1,
  Locale locale = const Locale('fr'),
}) async {
  setSurface(
    tester,
    formFactor == FormFactor.mobile ? mobileLandscape : desktopWindow,
  );
  final container = ProviderContainer(overrides: bed.overrides);
  addTearDown(container.dispose);
  unawaited(
    container
        .read(livePlayerProvider.notifier)
        .start(channels ?? testGroup, index, appLanguage: locale.languageCode),
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: verreHarness(
        LivePlayerScreen(
          onClose: onClose ?? () {},
          onOpenGuide: onOpenGuide ?? () {},
        ),
        formFactor: formFactor,
        textScale: textScale,
        locale: locale,
        center: false,
      ),
    ),
  );
  await tester.pump();
  return container;
}
