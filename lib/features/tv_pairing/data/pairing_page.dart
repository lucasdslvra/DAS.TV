import 'dart:convert';
import 'dart:ui' show Color;

import 'package:flutter/painting.dart' show TextStyle;

import '../../../core/design/theme/verre_metrics.dart';
import '../../../core/design/tokens/verre_tokens.g.dart';
import '../domain/pairing_page_texts.dart';
import '../domain/pairing_submission.dart';

/// Pages HTML servies au téléphone pendant le jumelage (US09).
///
/// Aucune maquette : une page statique, lisible sur un petit écran, en
/// thème sombre Verre. Couleurs, tailles et rayons viennent des tokens
/// (variables CSS), sans valeur en dur. Pas de ressource externe ; le
/// seul script, en ligne, désactive le bouton pendant l'envoi.
final class PairingPages {
  PairingPages(this.texts) : _style = _styleSheet();

  final PairingPageTexts texts;
  final String _style;

  static const _escape = HtmlEscape();

  /// Largeur de lecture de la page, sur un téléphone posé à plat.
  static const double _pageMaxWidth = 480;

  /// Saisie de secours : le code à 6 chiffres affiché sur la TV.
  String code({bool wrong = false}) => _page(
    heading: texts.codeHeading,
    body: [
      '<p class="muted">${_e(texts.codeText)}</p>',
      '<form method="post" action="/code">',
      _field(
        name: 'code',
        label: texts.codeLabel,
        error: wrong ? texts.codeWrong : null,
        attributes:
            'inputmode="numeric" pattern="[0-9 ]*" maxlength="7" '
            'autocomplete="one-time-code" required autofocus',
      ),
      '<button type="submit">${_e(texts.codeSubmit)}</button>',
      '</form>',
    ].join('\n'),
  );

  /// Formulaire M3U ou Xtream, porteur du jeton [token].
  ///
  /// [values] reprend la saisie précédente ; le mot de passe n'est jamais
  /// renvoyé.
  String form({
    required String token,
    PairingSourceType type = PairingSourceType.m3u,
    Map<PairingField, String> values = const {},
    Map<PairingField, String> errors = const {},
    String? banner,
  }) {
    final t = Uri.encodeQueryComponent(token);
    String tab(PairingSourceType value, String label) {
      final current = value == type ? ' aria-current="page"' : '';
      return '<a href="/pair?t=$t&amp;type=${value.name}"$current>'
          '${_e(label)}</a>';
    }

    String field(
      PairingField name,
      String label, {
      String attributes = '',
      String? hint,
    }) => _field(
      name: name.name,
      label: label,
      value: name == PairingField.password ? null : values[name],
      error: errors[name],
      hint: hint,
      attributes: attributes,
    );

    const urlInput =
        'type="url" inputmode="url" autocapitalize="off" autocomplete="off" '
        'spellcheck="false" required';
    const plainInput =
        'autocapitalize="off" autocomplete="off" spellcheck="false"';
    return _page(
      heading: texts.formHeading,
      body: [
        '<nav class="segmented" aria-label="${_e(texts.typeLabel)}">',
        tab(PairingSourceType.m3u, texts.typeM3u),
        tab(PairingSourceType.xtream, texts.typeXtream),
        '</nav>',
        if (banner != null) '<p class="banner" role="alert">${_e(banner)}</p>',
        '<form method="post" action="/pair" '
            'onsubmit="var b=this.querySelector(\'button\');'
            'b.disabled=true;b.textContent=b.dataset.sending">',
        '<input type="hidden" name="t" value="${_e(token)}">',
        '<input type="hidden" name="type" value="${type.name}">',
        if (type == PairingSourceType.m3u)
          field(PairingField.url, texts.urlLabel, attributes: urlInput)
        else ...[
          field(PairingField.server, texts.serverLabel, attributes: urlInput),
          field(
            PairingField.username,
            texts.usernameLabel,
            attributes: '$plainInput required',
          ),
          field(
            PairingField.password,
            texts.passwordLabel,
            attributes: 'type="password" autocomplete="off" required',
          ),
        ],
        field(
          PairingField.name,
          texts.nameLabel,
          attributes: plainInput,
          hint: texts.nameHint,
        ),
        '<button type="submit" data-sending="${_e(texts.sending)}">'
            '${_e(texts.submit)}</button>',
        '</form>',
        '<p class="warning">${_e(texts.warning)}</p>',
      ].join('\n'),
    );
  }

  /// Source ajoutée sur la TV.
  String done(String summary) => _message(
    texts.doneHeading,
    '${_e(summary)}</p><p class="muted">${_e(texts.doneText)}',
    success: true,
  );

  /// Jeton absent, faux ou déjà utilisé.
  String refused() => _message(texts.refusedHeading, _e(texts.refusedText));

  /// Un ajout est déjà en cours.
  String busy() => _message(texts.busyHeading, _e(texts.busyText));

  /// Trop de requêtes invalides.
  String closed() => _message(texts.closedHeading, _e(texts.closedText));

  String _message(String heading, String html, {bool success = false}) => _page(
    heading: heading,
    body: '<p class="${success ? 'success' : 'muted'}">$html</p>',
  );

  String _field({
    required String name,
    required String label,
    String? value,
    String? error,
    String? hint,
    String attributes = '',
  }) {
    final id = 'f-$name';
    final message = error ?? hint;
    final describedBy = message == null ? '' : ' aria-describedby="$id-m"';
    final invalid = error == null ? '' : ' aria-invalid="true"';
    return [
      '<div class="field">',
      '<label for="$id">${_e(label)}</label>',
      '<input id="$id" name="$name" value="${_e(value ?? '')}" '
          '$attributes$describedBy$invalid>',
      if (message != null)
        '<p id="$id-m" class="${error == null ? 'hint' : 'error'}">'
            '${_e(message)}</p>',
      '</div>',
    ].join('\n');
  }

  String _page({required String heading, required String body}) =>
      '''
<!doctype html>
<html lang="${_e(texts.languageCode)}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="referrer" content="no-referrer">
<meta name="color-scheme" content="dark">
<title>${_e(texts.pageTitle)}</title>
<style>$_style</style>
</head>
<body>
<main>
<p class="brand"><span class="mark" aria-hidden="true"></span>${_e(texts.appName)}</p>
<h1>${_e(heading)}</h1>
$body
<p class="note">${_e(texts.noContent)}</p>
</main>
</body>
</html>
''';

  static String _e(String text) => _escape.convert(text);

  /// Feuille de style : variables tirées des tokens sombres, puis règles.
  static String _styleSheet() {
    const c = VerreColors.dark;
    const s = VerreSpacing.standard;
    const r = VerreRadii.standard;
    const t = VerreTextStyles.standard;
    String px(double value) => '${_number(value)}px';
    String font(String name, TextStyle style) {
      final weight = style.fontWeight?.value ?? 400;
      final height = _number(style.height ?? 1);
      return '--$name: $weight ${px(style.fontSize!)}/$height var(--sans);';
    }

    final variables = [
      '--bg: ${_css(c.bg)};',
      '--surface-1: ${_css(c.surface1)};',
      '--surface-2: ${_css(c.surface2)};',
      '--separator: ${_css(c.separator)};',
      '--text-primary: ${_css(c.textPrimary)};',
      '--text-secondary: ${_css(c.textSecondary)};',
      '--text-tertiary: ${_css(c.textTertiary)};',
      '--inverse-bg: ${_css(c.inverseBg)};',
      '--inverse-text: ${_css(c.inverseText)};',
      '--accent: ${_css(c.accent)};',
      '--success: ${_css(c.success)};',
      '--warning: ${_css(c.warning)};',
      '--danger: ${_css(c.danger)};',
      '--s2: ${px(s.s2)}; --s3: ${px(s.s3)}; --s4: ${px(s.s4)};',
      '--s5: ${px(s.s5)}; --s6: ${px(s.s6)}; --s8: ${px(s.s8)};',
      '--r-sm: ${px(r.sm)}; --r-md: ${px(r.md)}; --r-xl: ${px(r.xl)};',
      '--r-full: ${px(r.full)};',
      '--disabled: ${_number(VerreMetrics.disabledOpacity)};',
      '--page-width: ${px(_pageMaxWidth)};',
      "--sans: ${VerreTextStyles.fontSans}, system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif;",
      font('title', t.title2),
      font('headline', t.headline),
      font('body', t.body),
      font('callout', t.callout),
      font('footnote', t.footnote),
    ].join('\n');
    return '''
:root { $variables }
* { box-sizing: border-box; }
body { margin: 0; background: var(--bg); color: var(--text-primary); font: var(--body); }
main { max-width: var(--page-width); margin: 0 auto; padding: var(--s8) var(--s5); display: flex; flex-direction: column; gap: var(--s5); }
p { margin: 0; }
h1 { margin: 0; font: var(--title); }
.brand { display: flex; align-items: center; gap: var(--s2); font: var(--headline); }
.mark { width: var(--s6); height: var(--s6); border-radius: var(--r-sm); background: var(--inverse-bg); }
.muted, .hint { color: var(--text-secondary); }
.hint { font: var(--footnote); color: var(--text-tertiary); }
.note { font: var(--footnote); color: var(--text-tertiary); }
form { display: flex; flex-direction: column; gap: var(--s5); }
.field { display: flex; flex-direction: column; gap: var(--s2); }
label { font: var(--footnote); font-weight: 600; color: var(--text-secondary); }
input { font: var(--body); color: var(--text-primary); background: var(--surface-1); border: 1px solid var(--surface-1); border-radius: var(--r-md); padding: var(--s3) var(--s4); width: 100%; }
input:focus { outline: none; border-color: var(--accent); }
input[aria-invalid] { border-color: var(--danger); }
.error { font: var(--footnote); color: var(--danger); }
button { font: var(--headline); color: var(--inverse-text); background: var(--inverse-bg); border: 0; border-radius: var(--r-full); padding: var(--s4) var(--s6); }
button:disabled { opacity: var(--disabled); }
.segmented { display: flex; gap: var(--s2); background: var(--surface-1); border-radius: var(--r-md); padding: var(--s2); }
.segmented a { flex: 1; text-align: center; padding: var(--s2); border-radius: var(--r-sm); color: var(--text-secondary); text-decoration: none; font: var(--callout); font-weight: 600; }
.segmented a[aria-current] { background: var(--surface-2); color: var(--text-primary); }
.banner { padding: var(--s3) var(--s4); border-radius: var(--r-md); background: var(--surface-1); color: var(--danger); }
.warning { font: var(--footnote); color: var(--warning); }
.success { color: var(--success); font: var(--headline); }
''';
  }

  static String _css(Color color) {
    int channel(double value) => (value * 255).round().clamp(0, 255);
    return 'rgba(${channel(color.r)}, ${channel(color.g)}, ${channel(color.b)}, '
        '${_number(color.a)})';
  }

  static String _number(double value) {
    final rounded = (value * 1000).round() / 1000;
    return rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
  }
}
