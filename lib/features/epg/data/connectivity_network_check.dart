import 'dart:io' show Platform;

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../core/utils/app_log.dart';

/// Vrai si le guide par défaut peut se télécharger maintenant (ADR 0026) :
/// sur Android et iOS, en Wi-Fi ou en réseau filaire seulement ; sur PC,
/// toujours. Si le type de connexion ne se lit pas, la mise à jour attend.
Future<bool> isOnUnmeteredNetwork() async {
  if (!Platform.isAndroid && !Platform.isIOS) return true;
  try {
    final results = await Connectivity().checkConnectivity();
    return results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
  } on Object catch (error) {
    AppLog.warning('Type de connexion illisible', error: error);
    return false;
  }
}
