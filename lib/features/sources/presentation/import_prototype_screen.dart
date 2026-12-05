import 'package:material_ui/material_ui.dart';

import '../../../core/design/theme/verre_context.dart';
import '../../../core/design/widgets/v_button.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/playlist_importer.dart';

/// Lance un essai d'import de [entryCount] entrées générées, fourni par
/// `app/` (la présentation n'importe pas `data/`).
typedef ImportPrototypeRunner = Future<ImportReport> Function(
  int entryCount,
  void Function(int inserted, int total) onProgress,
);

/// Nombre d'entrées de l'objectif de la spec.
const int prototypeEntryCount = 10000;

/// Prototype d'import (T07, route `/dev/import`, développement uniquement).
///
/// Mesure l'import d'une playlist générée de 10 000 entrées. L'indicateur
/// qui tourne pendant l'import rend visible un gel de l'interface ; la
/// mesure des images par seconde se fait dans DevTools, en mode profile.
/// L'écran d'import au design Verre arrive avec US01.
class ImportPrototypeScreen extends StatefulWidget {
  const ImportPrototypeScreen({required this.runImport, super.key});

  final ImportPrototypeRunner runImport;

  @override
  State<ImportPrototypeScreen> createState() => _ImportPrototypeScreenState();
}

class _ImportPrototypeScreenState extends State<ImportPrototypeScreen> {
  bool _running = false;
  int _inserted = 0;
  int _total = 0;
  ImportReport? _report;
  bool _failed = false;

  Future<void> _run() async {
    setState(() {
      _running = true;
      _inserted = 0;
      _total = 0;
      _report = null;
      _failed = false;
    });
    try {
      final report = await widget.runImport(prototypeEntryCount, (
        inserted,
        total,
      ) {
        if (mounted) {
          setState(() {
            _inserted = inserted;
            _total = total;
          });
        }
      });
      if (mounted) setState(() => _report = report);
    } on Exception {
      // Détail masqué dans le journal (AppLog), jamais à l'écran.
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verre = context.verre;
    final space = verre.space;
    final report = _report;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importProtoTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.s5),
          children: [
            Text(l10n.importProtoHint, style: verre.text.body),
            SizedBox(height: space.s5),
            FocusTraversalGroup(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: VButton(
                  label: l10n.importProtoRun(prototypeEntryCount),
                  onPressed: _running ? null : _run,
                ),
              ),
            ),
            SizedBox(height: space.s5),
            if (_running) ...[
              Row(
                children: [
                  SizedBox.square(
                    dimension: space.s6,
                    child: CircularProgressIndicator(
                      color: verre.colors.accent,
                    ),
                  ),
                  SizedBox(width: space.s4),
                  Expanded(
                    child: Text(
                      l10n.importProtoProgress(_inserted, _total),
                      style: verre.text.body.tabular,
                    ),
                  ),
                ],
              ),
              SizedBox(height: space.s3),
              LinearProgressIndicator(
                value: _total == 0 ? null : _inserted / _total,
                color: verre.colors.accent,
                backgroundColor: verre.colors.surface1,
              ),
            ],
            if (report != null)
              for (final line in [
                l10n.importProtoCount(report.channelCount),
                l10n.importProtoParse(report.parseDuration.inMilliseconds),
                l10n.importProtoInsert(report.insertDuration.inMilliseconds),
                l10n.importProtoTotal(report.totalDuration.inMilliseconds),
              ])
                Padding(
                  padding: EdgeInsets.only(bottom: space.s2),
                  child: Text(line, style: verre.text.body.tabular),
                ),
            if (_failed)
              Text(
                l10n.importProtoFailed,
                style: verre.text.body.copyWith(color: verre.colors.danger),
              ),
          ],
        ),
      ),
    );
  }
}
