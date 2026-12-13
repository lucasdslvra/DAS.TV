import 'dart:async';
import 'dart:io';

import 'package:network_info_plus/network_info_plus.dart';

import '../../../core/utils/app_log.dart';
import '../domain/pairing_server.dart';

/// Adresse IPv4 de la TV sur le réseau local (US09).
///
/// D'abord l'adresse Wi-Fi (`network_info_plus`, nommé par la spec), puis
/// une adresse privée des interfaces réseau : une TV en Ethernet n'a pas
/// d'adresse Wi-Fi.
final class NetworkLocalAddressFinder implements LocalAddressFinder {
  NetworkLocalAddressFinder({
    Future<String?> Function()? wifiAddress,
    Future<List<NetworkInterface>> Function()? interfaces,
  }) : _wifiAddress = wifiAddress ?? (() => NetworkInfo().getWifiIP()),
       _interfaces =
           interfaces ??
           (() => NetworkInterface.list(type: InternetAddressType.IPv4));

  final Future<String?> Function() _wifiAddress;
  final Future<List<NetworkInterface>> Function() _interfaces;

  static const Duration _timeout = Duration(seconds: 3);

  @override
  Future<String?> find() async {
    try {
      final wifi = await _wifiAddress().timeout(_timeout);
      if (wifi != null && isPrivateIpv4(wifi)) return wifi;
    } on Object catch (error) {
      AppLog.warning('Jumelage : adresse Wi-Fi indisponible', error: error);
    }
    try {
      final interfaces = await _interfaces().timeout(_timeout);
      return pickLocalAddress({
        for (final interface in interfaces)
          interface.name: [
            for (final address in interface.addresses) address.address,
          ],
      });
    } on Object catch (error) {
      AppLog.warning('Jumelage : interfaces réseau illisibles', error: error);
      return null;
    }
  }
}

/// Première adresse privée de [interfaces] (nom → adresses), celles du
/// Wi-Fi et de l'Ethernet d'abord ; `null` s'il n'y en a pas.
String? pickLocalAddress(Map<String, List<String>> interfaces) {
  int rank(String name) {
    final lower = name.toLowerCase();
    if (lower.startsWith('wlan') || lower.startsWith('wl')) return 0;
    if (lower.startsWith('eth') || lower.startsWith('en')) return 1;
    return 2;
  }

  final names = interfaces.keys.toList()
    ..sort((a, b) => rank(a).compareTo(rank(b)));
  for (final name in names) {
    for (final address in interfaces[name]!) {
      if (isPrivateIpv4(address)) return address;
    }
  }
  return null;
}

/// Adresse IPv4 d'un réseau privé (10/8, 172.16/12, 192.168/16).
bool isPrivateIpv4(String address) {
  final parts = address.split('.');
  if (parts.length != 4) return false;
  final bytes = parts.map(int.tryParse).toList();
  if (bytes.any((byte) => byte == null || byte < 0 || byte > 255)) {
    return false;
  }
  final [a, b, _, _] = bytes.cast<int>();
  return a == 10 || (a == 172 && b >= 16 && b <= 31) || (a == 192 && b == 168);
}
