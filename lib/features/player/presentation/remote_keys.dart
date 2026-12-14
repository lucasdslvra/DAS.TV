import 'package:flutter/services.dart';

/// Touches lecture/pause d'une télécommande (T09) : elles agissent comme
/// Espace, quel que soit l'élément focalisé.
bool isMediaPauseKey(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.mediaPlayPause ||
    key == LogicalKeyboardKey.mediaPlay ||
    key == LogicalKeyboardKey.mediaPause;

/// Avance rapide (comme →) ; [isMediaRewindKey] : retour rapide (comme ←).
bool isMediaFastForwardKey(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.mediaFastForward;

bool isMediaRewindKey(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.mediaRewind;

/// Touche OK de la télécommande (et Entrée du clavier), quand aucun bouton
/// n'a le focus (T10).
bool isRemoteOkKey(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.select ||
    key == LogicalKeyboardKey.enter ||
    key == LogicalKeyboardKey.numpadEnter ||
    key == LogicalKeyboardKey.gameButtonA;
