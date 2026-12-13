import 'package:dastv/features/tv_pairing/data/network_local_address_finder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adresses privées IPv4 seulement', () {
    expect(isPrivateIpv4('192.168.1.42'), isTrue);
    expect(isPrivateIpv4('10.0.0.5'), isTrue);
    expect(isPrivateIpv4('172.16.0.1'), isTrue);
    expect(isPrivateIpv4('172.31.255.1'), isTrue);
    expect(isPrivateIpv4('172.32.0.1'), isFalse);
    expect(isPrivateIpv4('8.8.8.8'), isFalse);
    expect(isPrivateIpv4('127.0.0.1'), isFalse);
    expect(isPrivateIpv4('169.254.3.4'), isFalse);
    expect(isPrivateIpv4('192.168.1'), isFalse);
    expect(isPrivateIpv4('192.168.1.300'), isFalse);
  });

  test('Wi-Fi puis Ethernet, sans les adresses publiques', () {
    expect(
      pickLocalAddress({
        'docker0': ['172.17.0.1'],
        'eth0': ['192.168.1.20'],
        'wlan0': ['192.168.1.42'],
      }),
      '192.168.1.42',
    );
    expect(
      pickLocalAddress({
        'tun0': ['8.8.4.4'],
        'eth0': ['10.0.0.7'],
      }),
      '10.0.0.7',
    );
    expect(pickLocalAddress({'lo': []}), isNull);
  });

  test(
    'l\'adresse Wi-Fi d\'abord ; une TV en Ethernet trouve la sienne',
    () async {
      final wifi = NetworkLocalAddressFinder(
        wifiAddress: () async => '192.168.1.42',
        interfaces: () async => throw StateError('non appelé'),
      );
      expect(await wifi.find(), '192.168.1.42');

      final ethernet = NetworkLocalAddressFinder(
        wifiAddress: () async => null,
        interfaces: () async => [],
      );
      expect(await ethernet.find(), isNull);

      final failing = NetworkLocalAddressFinder(
        wifiAddress: () async => throw StateError('pas de Wi-Fi'),
        interfaces: () async => throw StateError('pas de réseau'),
      );
      expect(await failing.find(), isNull);
    },
  );
}
