import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Appareil faible (T11, ADR 0034) : 1,5 Go de mémoire vive au plus, comme
/// les Fire TV Stick HD et Lite. Lu au démarrage par `bootstrap`
/// (`detectLowEndDevice`) ; `false` par défaut et dans les tests.
///
/// Réduit les effets (thème Verre), le cache des images en mémoire, la
/// taille des images de fond et la mémoire tampon du lecteur.
final lowEndDeviceProvider = Provider<bool>((ref) => false);

/// Cache des images décodées sur un appareil faible : 40 Mo au lieu des
/// 100 Mo de Flutter.
const int lowEndImageCacheBytes = 40 * 1024 * 1024;
