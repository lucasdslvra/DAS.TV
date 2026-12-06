import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/programme.dart';
import 'epg_providers.dart';

/// Construit un widget avec le programme en cours et les suivants de la
/// chaîne du guide [guideId] (`Channel.guideId`), vus à la minute courante.
///
/// Sans guide ([guideId] `null`, aucun programme, base pas encore lue),
/// [builder] reçoit [ChannelSchedule.empty] : la chaîne s'affiche sans
/// programme, sans erreur (US04).
class ChannelScheduleBuilder extends ConsumerWidget {
  const ChannelScheduleBuilder({
    super.key,
    required this.guideId,
    required this.builder,
  });

  final int? guideId;
  final Widget Function(
    BuildContext context,
    ChannelSchedule schedule,
    DateTime now,
  )
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(minuteProvider).value ?? ref.watch(clockProvider)();
    final schedule = ref.watch(channelScheduleProvider(guideId));
    return builder(context, schedule, now);
  }
}
