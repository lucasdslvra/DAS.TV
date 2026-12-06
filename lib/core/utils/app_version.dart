/// Version de l'app, identique à celle de `pubspec.yaml` (vérifié par
/// `test/core/utils/app_version_test.dart`).
const appVersion = '1.1.0';

/// User-Agent envoyé quand ni la chaîne, ni la source, ni les réglages n'en
/// imposent un (US15).
const defaultUserAgent = 'dastv/$appVersion';

/// Dépôt GitHub de l'app, `propriétaire/nom`.
const githubRepository = 'lucasdslvra/DAS.TV';

/// Page du dépôt GitHub : tickets pré-remplis (rapports de plantage, US15)
/// et pages des releases (US17).
const githubRepositoryUrl = 'https://github.com/$githubRepository';
