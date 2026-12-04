// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class ChannelsFts extends Table
    with
        TableInfo<ChannelsFts, ChannelsFt>,
        VirtualTableInfo<ChannelsFts, ChannelsFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ChannelsFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [nom];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channels_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChannelsFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  ChannelsFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelsFt(
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      ),
    );
  }

  @override
  ChannelsFts createAlias(String alias) {
    return ChannelsFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(nom, content = \'channels\', content_rowid = \'id\', tokenize = \'unicode61 remove_diacritics 2\')';
}

class ChannelsFt extends DataClass implements Insertable<ChannelsFt> {
  final String? nom;
  const ChannelsFt({this.nom});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || nom != null) {
      map['nom'] = Variable<String>(nom);
    }
    return map;
  }

  ChannelsFtsCompanion toCompanion(bool nullToAbsent) {
    return ChannelsFtsCompanion(
      nom: nom == null && nullToAbsent ? const Value.absent() : Value(nom),
    );
  }

  factory ChannelsFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelsFt(nom: serializer.fromJson<String?>(json['nom']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'nom': serializer.toJson<String?>(nom)};
  }

  ChannelsFt copyWith({Value<String?> nom = const Value.absent()}) =>
      ChannelsFt(nom: nom.present ? nom.value : this.nom);
  ChannelsFt copyWithCompanion(ChannelsFtsCompanion data) {
    return ChannelsFt(nom: data.nom.present ? data.nom.value : this.nom);
  }

  @override
  String toString() {
    return (StringBuffer('ChannelsFt(')
          ..write('nom: $nom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => nom.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ChannelsFt && other.nom == this.nom);
}

class ChannelsFtsCompanion extends UpdateCompanion<ChannelsFt> {
  final Value<String?> nom;
  final Value<int> rowid;
  const ChannelsFtsCompanion({
    this.nom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChannelsFtsCompanion.insert({
    this.nom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<ChannelsFt> custom({
    Expression<String>? nom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nom != null) 'nom': nom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChannelsFtsCompanion copyWith({Value<String?>? nom, Value<int>? rowid}) {
    return ChannelsFtsCompanion(
      nom: nom ?? this.nom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelsFtsCompanion(')
          ..write('nom: $nom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SourcesTable extends Sources with TableInfo<$SourcesTable, SourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SourceKind, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SourceKind>($SourcesTable.$convertertype);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _epgUrlMeta = const VerificationMeta('epgUrl');
  @override
  late final GeneratedColumn<String> epgUrl = GeneratedColumn<String>(
    'epg_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAgentMeta = const VerificationMeta(
    'userAgent',
  );
  @override
  late final GeneratedColumn<String> userAgent = GeneratedColumn<String>(
    'user_agent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refererMeta = const VerificationMeta(
    'referer',
  );
  @override
  late final GeneratedColumn<String> referer = GeneratedColumn<String>(
    'referer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _majLeMeta = const VerificationMeta('majLe');
  @override
  late final GeneratedColumn<DateTime> majLe = GeneratedColumn<DateTime>(
    'maj_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nom,
    type,
    url,
    epgUrl,
    userAgent,
    referer,
    majLe,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('epg_url')) {
      context.handle(
        _epgUrlMeta,
        epgUrl.isAcceptableOrUnknown(data['epg_url']!, _epgUrlMeta),
      );
    }
    if (data.containsKey('user_agent')) {
      context.handle(
        _userAgentMeta,
        userAgent.isAcceptableOrUnknown(data['user_agent']!, _userAgentMeta),
      );
    }
    if (data.containsKey('referer')) {
      context.handle(
        _refererMeta,
        referer.isAcceptableOrUnknown(data['referer']!, _refererMeta),
      );
    }
    if (data.containsKey('maj_le')) {
      context.handle(
        _majLeMeta,
        majLe.isAcceptableOrUnknown(data['maj_le']!, _majLeMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      type: $SourcesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      epgUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}epg_url'],
      ),
      userAgent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_agent'],
      ),
      referer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referer'],
      ),
      majLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}maj_le'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $SourcesTable createAlias(String alias) {
    return $SourcesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SourceKind, String, String> $convertertype =
      const EnumNameConverter<SourceKind>(SourceKind.values);
}

class SourceRow extends DataClass implements Insertable<SourceRow> {
  final int id;
  final String nom;
  final SourceKind type;
  final String url;
  final String? epgUrl;
  final String? userAgent;
  final String? referer;

  /// Dernier rafraîchissement réussi (RG4), en UTC.
  final DateTime? majLe;
  final bool active;
  const SourceRow({
    required this.id,
    required this.nom,
    required this.type,
    required this.url,
    this.epgUrl,
    this.userAgent,
    this.referer,
    this.majLe,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    {
      map['type'] = Variable<String>($SourcesTable.$convertertype.toSql(type));
    }
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || epgUrl != null) {
      map['epg_url'] = Variable<String>(epgUrl);
    }
    if (!nullToAbsent || userAgent != null) {
      map['user_agent'] = Variable<String>(userAgent);
    }
    if (!nullToAbsent || referer != null) {
      map['referer'] = Variable<String>(referer);
    }
    if (!nullToAbsent || majLe != null) {
      map['maj_le'] = Variable<DateTime>(majLe);
    }
    map['active'] = Variable<bool>(active);
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      id: Value(id),
      nom: Value(nom),
      type: Value(type),
      url: Value(url),
      epgUrl: epgUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(epgUrl),
      userAgent: userAgent == null && nullToAbsent
          ? const Value.absent()
          : Value(userAgent),
      referer: referer == null && nullToAbsent
          ? const Value.absent()
          : Value(referer),
      majLe: majLe == null && nullToAbsent
          ? const Value.absent()
          : Value(majLe),
      active: Value(active),
    );
  }

  factory SourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceRow(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      type: $SourcesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      url: serializer.fromJson<String>(json['url']),
      epgUrl: serializer.fromJson<String?>(json['epgUrl']),
      userAgent: serializer.fromJson<String?>(json['userAgent']),
      referer: serializer.fromJson<String?>(json['referer']),
      majLe: serializer.fromJson<DateTime?>(json['majLe']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'type': serializer.toJson<String>(
        $SourcesTable.$convertertype.toJson(type),
      ),
      'url': serializer.toJson<String>(url),
      'epgUrl': serializer.toJson<String?>(epgUrl),
      'userAgent': serializer.toJson<String?>(userAgent),
      'referer': serializer.toJson<String?>(referer),
      'majLe': serializer.toJson<DateTime?>(majLe),
      'active': serializer.toJson<bool>(active),
    };
  }

  SourceRow copyWith({
    int? id,
    String? nom,
    SourceKind? type,
    String? url,
    Value<String?> epgUrl = const Value.absent(),
    Value<String?> userAgent = const Value.absent(),
    Value<String?> referer = const Value.absent(),
    Value<DateTime?> majLe = const Value.absent(),
    bool? active,
  }) => SourceRow(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    type: type ?? this.type,
    url: url ?? this.url,
    epgUrl: epgUrl.present ? epgUrl.value : this.epgUrl,
    userAgent: userAgent.present ? userAgent.value : this.userAgent,
    referer: referer.present ? referer.value : this.referer,
    majLe: majLe.present ? majLe.value : this.majLe,
    active: active ?? this.active,
  );
  SourceRow copyWithCompanion(SourcesCompanion data) {
    return SourceRow(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      type: data.type.present ? data.type.value : this.type,
      url: data.url.present ? data.url.value : this.url,
      epgUrl: data.epgUrl.present ? data.epgUrl.value : this.epgUrl,
      userAgent: data.userAgent.present ? data.userAgent.value : this.userAgent,
      referer: data.referer.present ? data.referer.value : this.referer,
      majLe: data.majLe.present ? data.majLe.value : this.majLe,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceRow(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('type: $type, ')
          ..write('url: $url, ')
          ..write('epgUrl: $epgUrl, ')
          ..write('userAgent: $userAgent, ')
          ..write('referer: $referer, ')
          ..write('majLe: $majLe, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nom,
    type,
    url,
    epgUrl,
    userAgent,
    referer,
    majLe,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceRow &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.type == this.type &&
          other.url == this.url &&
          other.epgUrl == this.epgUrl &&
          other.userAgent == this.userAgent &&
          other.referer == this.referer &&
          other.majLe == this.majLe &&
          other.active == this.active);
}

class SourcesCompanion extends UpdateCompanion<SourceRow> {
  final Value<int> id;
  final Value<String> nom;
  final Value<SourceKind> type;
  final Value<String> url;
  final Value<String?> epgUrl;
  final Value<String?> userAgent;
  final Value<String?> referer;
  final Value<DateTime?> majLe;
  final Value<bool> active;
  const SourcesCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.type = const Value.absent(),
    this.url = const Value.absent(),
    this.epgUrl = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.referer = const Value.absent(),
    this.majLe = const Value.absent(),
    this.active = const Value.absent(),
  });
  SourcesCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    required SourceKind type,
    required String url,
    this.epgUrl = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.referer = const Value.absent(),
    this.majLe = const Value.absent(),
    this.active = const Value.absent(),
  }) : nom = Value(nom),
       type = Value(type),
       url = Value(url);
  static Insertable<SourceRow> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? type,
    Expression<String>? url,
    Expression<String>? epgUrl,
    Expression<String>? userAgent,
    Expression<String>? referer,
    Expression<DateTime>? majLe,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (type != null) 'type': type,
      if (url != null) 'url': url,
      if (epgUrl != null) 'epg_url': epgUrl,
      if (userAgent != null) 'user_agent': userAgent,
      if (referer != null) 'referer': referer,
      if (majLe != null) 'maj_le': majLe,
      if (active != null) 'active': active,
    });
  }

  SourcesCompanion copyWith({
    Value<int>? id,
    Value<String>? nom,
    Value<SourceKind>? type,
    Value<String>? url,
    Value<String?>? epgUrl,
    Value<String?>? userAgent,
    Value<String?>? referer,
    Value<DateTime?>? majLe,
    Value<bool>? active,
  }) {
    return SourcesCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      type: type ?? this.type,
      url: url ?? this.url,
      epgUrl: epgUrl ?? this.epgUrl,
      userAgent: userAgent ?? this.userAgent,
      referer: referer ?? this.referer,
      majLe: majLe ?? this.majLe,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $SourcesTable.$convertertype.toSql(type.value),
      );
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (epgUrl.present) {
      map['epg_url'] = Variable<String>(epgUrl.value);
    }
    if (userAgent.present) {
      map['user_agent'] = Variable<String>(userAgent.value);
    }
    if (referer.present) {
      map['referer'] = Variable<String>(referer.value);
    }
    if (majLe.present) {
      map['maj_le'] = Variable<DateTime>(majLe.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('type: $type, ')
          ..write('url: $url, ')
          ..write('epgUrl: $epgUrl, ')
          ..write('userAgent: $userAgent, ')
          ..write('referer: $referer, ')
          ..write('majLe: $majLe, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $ChannelsTable extends Channels
    with TableInfo<$ChannelsTable, ChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _streamUrlMeta = const VerificationMeta(
    'streamUrl',
  );
  @override
  late final GeneratedColumn<String> streamUrl = GeneratedColumn<String>(
    'stream_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomNormaliseMeta = const VerificationMeta(
    'nomNormalise',
  );
  @override
  late final GeneratedColumn<String> nomNormalise = GeneratedColumn<String>(
    'nom_normalise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tvgIdMeta = const VerificationMeta('tvgId');
  @override
  late final GeneratedColumn<String> tvgId = GeneratedColumn<String>(
    'tvg_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<String> logo = GeneratedColumn<String>(
    'logo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupeMeta = const VerificationMeta('groupe');
  @override
  late final GeneratedColumn<String> groupe = GeneratedColumn<String>(
    'groupe',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catchupJoursMeta = const VerificationMeta(
    'catchupJours',
  );
  @override
  late final GeneratedColumn<int> catchupJours = GeneratedColumn<int>(
    'catchup_jours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAgentMeta = const VerificationMeta(
    'userAgent',
  );
  @override
  late final GeneratedColumn<String> userAgent = GeneratedColumn<String>(
    'user_agent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refererMeta = const VerificationMeta(
    'referer',
  );
  @override
  late final GeneratedColumn<String> referer = GeneratedColumn<String>(
    'referer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    streamUrl,
    nom,
    nomNormalise,
    tvgId,
    logo,
    groupe,
    position,
    catchupJours,
    userAgent,
    referer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('stream_url')) {
      context.handle(
        _streamUrlMeta,
        streamUrl.isAcceptableOrUnknown(data['stream_url']!, _streamUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_streamUrlMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('nom_normalise')) {
      context.handle(
        _nomNormaliseMeta,
        nomNormalise.isAcceptableOrUnknown(
          data['nom_normalise']!,
          _nomNormaliseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nomNormaliseMeta);
    }
    if (data.containsKey('tvg_id')) {
      context.handle(
        _tvgIdMeta,
        tvgId.isAcceptableOrUnknown(data['tvg_id']!, _tvgIdMeta),
      );
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    if (data.containsKey('groupe')) {
      context.handle(
        _groupeMeta,
        groupe.isAcceptableOrUnknown(data['groupe']!, _groupeMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('catchup_jours')) {
      context.handle(
        _catchupJoursMeta,
        catchupJours.isAcceptableOrUnknown(
          data['catchup_jours']!,
          _catchupJoursMeta,
        ),
      );
    }
    if (data.containsKey('user_agent')) {
      context.handle(
        _userAgentMeta,
        userAgent.isAcceptableOrUnknown(data['user_agent']!, _userAgentMeta),
      );
    }
    if (data.containsKey('referer')) {
      context.handle(
        _refererMeta,
        referer.isAcceptableOrUnknown(data['referer']!, _refererMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, streamUrl},
  ];
  @override
  ChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      streamUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_url'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      nomNormalise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_normalise'],
      )!,
      tvgId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tvg_id'],
      ),
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo'],
      ),
      groupe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}groupe'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      catchupJours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}catchup_jours'],
      ),
      userAgent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_agent'],
      ),
      referer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referer'],
      ),
    );
  }

  @override
  $ChannelsTable createAlias(String alias) {
    return $ChannelsTable(attachedDatabase, alias);
  }
}

class ChannelRow extends DataClass implements Insertable<ChannelRow> {
  final int id;
  final int sourceId;
  final String streamUrl;
  final String nom;
  final String nomNormalise;
  final String? tvgId;
  final String? logo;
  final String? groupe;
  final int position;
  final int? catchupJours;
  final String? userAgent;
  final String? referer;
  const ChannelRow({
    required this.id,
    required this.sourceId,
    required this.streamUrl,
    required this.nom,
    required this.nomNormalise,
    this.tvgId,
    this.logo,
    this.groupe,
    required this.position,
    this.catchupJours,
    this.userAgent,
    this.referer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<int>(sourceId);
    map['stream_url'] = Variable<String>(streamUrl);
    map['nom'] = Variable<String>(nom);
    map['nom_normalise'] = Variable<String>(nomNormalise);
    if (!nullToAbsent || tvgId != null) {
      map['tvg_id'] = Variable<String>(tvgId);
    }
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<String>(logo);
    }
    if (!nullToAbsent || groupe != null) {
      map['groupe'] = Variable<String>(groupe);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || catchupJours != null) {
      map['catchup_jours'] = Variable<int>(catchupJours);
    }
    if (!nullToAbsent || userAgent != null) {
      map['user_agent'] = Variable<String>(userAgent);
    }
    if (!nullToAbsent || referer != null) {
      map['referer'] = Variable<String>(referer);
    }
    return map;
  }

  ChannelsCompanion toCompanion(bool nullToAbsent) {
    return ChannelsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      streamUrl: Value(streamUrl),
      nom: Value(nom),
      nomNormalise: Value(nomNormalise),
      tvgId: tvgId == null && nullToAbsent
          ? const Value.absent()
          : Value(tvgId),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
      groupe: groupe == null && nullToAbsent
          ? const Value.absent()
          : Value(groupe),
      position: Value(position),
      catchupJours: catchupJours == null && nullToAbsent
          ? const Value.absent()
          : Value(catchupJours),
      userAgent: userAgent == null && nullToAbsent
          ? const Value.absent()
          : Value(userAgent),
      referer: referer == null && nullToAbsent
          ? const Value.absent()
          : Value(referer),
    );
  }

  factory ChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<int>(json['sourceId']),
      streamUrl: serializer.fromJson<String>(json['streamUrl']),
      nom: serializer.fromJson<String>(json['nom']),
      nomNormalise: serializer.fromJson<String>(json['nomNormalise']),
      tvgId: serializer.fromJson<String?>(json['tvgId']),
      logo: serializer.fromJson<String?>(json['logo']),
      groupe: serializer.fromJson<String?>(json['groupe']),
      position: serializer.fromJson<int>(json['position']),
      catchupJours: serializer.fromJson<int?>(json['catchupJours']),
      userAgent: serializer.fromJson<String?>(json['userAgent']),
      referer: serializer.fromJson<String?>(json['referer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<int>(sourceId),
      'streamUrl': serializer.toJson<String>(streamUrl),
      'nom': serializer.toJson<String>(nom),
      'nomNormalise': serializer.toJson<String>(nomNormalise),
      'tvgId': serializer.toJson<String?>(tvgId),
      'logo': serializer.toJson<String?>(logo),
      'groupe': serializer.toJson<String?>(groupe),
      'position': serializer.toJson<int>(position),
      'catchupJours': serializer.toJson<int?>(catchupJours),
      'userAgent': serializer.toJson<String?>(userAgent),
      'referer': serializer.toJson<String?>(referer),
    };
  }

  ChannelRow copyWith({
    int? id,
    int? sourceId,
    String? streamUrl,
    String? nom,
    String? nomNormalise,
    Value<String?> tvgId = const Value.absent(),
    Value<String?> logo = const Value.absent(),
    Value<String?> groupe = const Value.absent(),
    int? position,
    Value<int?> catchupJours = const Value.absent(),
    Value<String?> userAgent = const Value.absent(),
    Value<String?> referer = const Value.absent(),
  }) => ChannelRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    streamUrl: streamUrl ?? this.streamUrl,
    nom: nom ?? this.nom,
    nomNormalise: nomNormalise ?? this.nomNormalise,
    tvgId: tvgId.present ? tvgId.value : this.tvgId,
    logo: logo.present ? logo.value : this.logo,
    groupe: groupe.present ? groupe.value : this.groupe,
    position: position ?? this.position,
    catchupJours: catchupJours.present ? catchupJours.value : this.catchupJours,
    userAgent: userAgent.present ? userAgent.value : this.userAgent,
    referer: referer.present ? referer.value : this.referer,
  );
  ChannelRow copyWithCompanion(ChannelsCompanion data) {
    return ChannelRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      streamUrl: data.streamUrl.present ? data.streamUrl.value : this.streamUrl,
      nom: data.nom.present ? data.nom.value : this.nom,
      nomNormalise: data.nomNormalise.present
          ? data.nomNormalise.value
          : this.nomNormalise,
      tvgId: data.tvgId.present ? data.tvgId.value : this.tvgId,
      logo: data.logo.present ? data.logo.value : this.logo,
      groupe: data.groupe.present ? data.groupe.value : this.groupe,
      position: data.position.present ? data.position.value : this.position,
      catchupJours: data.catchupJours.present
          ? data.catchupJours.value
          : this.catchupJours,
      userAgent: data.userAgent.present ? data.userAgent.value : this.userAgent,
      referer: data.referer.present ? data.referer.value : this.referer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('nom: $nom, ')
          ..write('nomNormalise: $nomNormalise, ')
          ..write('tvgId: $tvgId, ')
          ..write('logo: $logo, ')
          ..write('groupe: $groupe, ')
          ..write('position: $position, ')
          ..write('catchupJours: $catchupJours, ')
          ..write('userAgent: $userAgent, ')
          ..write('referer: $referer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    streamUrl,
    nom,
    nomNormalise,
    tvgId,
    logo,
    groupe,
    position,
    catchupJours,
    userAgent,
    referer,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.streamUrl == this.streamUrl &&
          other.nom == this.nom &&
          other.nomNormalise == this.nomNormalise &&
          other.tvgId == this.tvgId &&
          other.logo == this.logo &&
          other.groupe == this.groupe &&
          other.position == this.position &&
          other.catchupJours == this.catchupJours &&
          other.userAgent == this.userAgent &&
          other.referer == this.referer);
}

class ChannelsCompanion extends UpdateCompanion<ChannelRow> {
  final Value<int> id;
  final Value<int> sourceId;
  final Value<String> streamUrl;
  final Value<String> nom;
  final Value<String> nomNormalise;
  final Value<String?> tvgId;
  final Value<String?> logo;
  final Value<String?> groupe;
  final Value<int> position;
  final Value<int?> catchupJours;
  final Value<String?> userAgent;
  final Value<String?> referer;
  const ChannelsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.streamUrl = const Value.absent(),
    this.nom = const Value.absent(),
    this.nomNormalise = const Value.absent(),
    this.tvgId = const Value.absent(),
    this.logo = const Value.absent(),
    this.groupe = const Value.absent(),
    this.position = const Value.absent(),
    this.catchupJours = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.referer = const Value.absent(),
  });
  ChannelsCompanion.insert({
    this.id = const Value.absent(),
    required int sourceId,
    required String streamUrl,
    required String nom,
    required String nomNormalise,
    this.tvgId = const Value.absent(),
    this.logo = const Value.absent(),
    this.groupe = const Value.absent(),
    required int position,
    this.catchupJours = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.referer = const Value.absent(),
  }) : sourceId = Value(sourceId),
       streamUrl = Value(streamUrl),
       nom = Value(nom),
       nomNormalise = Value(nomNormalise),
       position = Value(position);
  static Insertable<ChannelRow> custom({
    Expression<int>? id,
    Expression<int>? sourceId,
    Expression<String>? streamUrl,
    Expression<String>? nom,
    Expression<String>? nomNormalise,
    Expression<String>? tvgId,
    Expression<String>? logo,
    Expression<String>? groupe,
    Expression<int>? position,
    Expression<int>? catchupJours,
    Expression<String>? userAgent,
    Expression<String>? referer,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (streamUrl != null) 'stream_url': streamUrl,
      if (nom != null) 'nom': nom,
      if (nomNormalise != null) 'nom_normalise': nomNormalise,
      if (tvgId != null) 'tvg_id': tvgId,
      if (logo != null) 'logo': logo,
      if (groupe != null) 'groupe': groupe,
      if (position != null) 'position': position,
      if (catchupJours != null) 'catchup_jours': catchupJours,
      if (userAgent != null) 'user_agent': userAgent,
      if (referer != null) 'referer': referer,
    });
  }

  ChannelsCompanion copyWith({
    Value<int>? id,
    Value<int>? sourceId,
    Value<String>? streamUrl,
    Value<String>? nom,
    Value<String>? nomNormalise,
    Value<String?>? tvgId,
    Value<String?>? logo,
    Value<String?>? groupe,
    Value<int>? position,
    Value<int?>? catchupJours,
    Value<String?>? userAgent,
    Value<String?>? referer,
  }) {
    return ChannelsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      streamUrl: streamUrl ?? this.streamUrl,
      nom: nom ?? this.nom,
      nomNormalise: nomNormalise ?? this.nomNormalise,
      tvgId: tvgId ?? this.tvgId,
      logo: logo ?? this.logo,
      groupe: groupe ?? this.groupe,
      position: position ?? this.position,
      catchupJours: catchupJours ?? this.catchupJours,
      userAgent: userAgent ?? this.userAgent,
      referer: referer ?? this.referer,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (streamUrl.present) {
      map['stream_url'] = Variable<String>(streamUrl.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (nomNormalise.present) {
      map['nom_normalise'] = Variable<String>(nomNormalise.value);
    }
    if (tvgId.present) {
      map['tvg_id'] = Variable<String>(tvgId.value);
    }
    if (logo.present) {
      map['logo'] = Variable<String>(logo.value);
    }
    if (groupe.present) {
      map['groupe'] = Variable<String>(groupe.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (catchupJours.present) {
      map['catchup_jours'] = Variable<int>(catchupJours.value);
    }
    if (userAgent.present) {
      map['user_agent'] = Variable<String>(userAgent.value);
    }
    if (referer.present) {
      map['referer'] = Variable<String>(referer.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('nom: $nom, ')
          ..write('nomNormalise: $nomNormalise, ')
          ..write('tvgId: $tvgId, ')
          ..write('logo: $logo, ')
          ..write('groupe: $groupe, ')
          ..write('position: $position, ')
          ..write('catchupJours: $catchupJours, ')
          ..write('userAgent: $userAgent, ')
          ..write('referer: $referer')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _streamUrlMeta = const VerificationMeta(
    'streamUrl',
  );
  @override
  late final GeneratedColumn<String> streamUrl = GeneratedColumn<String>(
    'stream_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ajouteLeMeta = const VerificationMeta(
    'ajouteLe',
  );
  @override
  late final GeneratedColumn<DateTime> ajouteLe = GeneratedColumn<DateTime>(
    'ajoute_le',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sourceId, streamUrl, ajouteLe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('stream_url')) {
      context.handle(
        _streamUrlMeta,
        streamUrl.isAcceptableOrUnknown(data['stream_url']!, _streamUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_streamUrlMeta);
    }
    if (data.containsKey('ajoute_le')) {
      context.handle(
        _ajouteLeMeta,
        ajouteLe.isAcceptableOrUnknown(data['ajoute_le']!, _ajouteLeMeta),
      );
    } else if (isInserting) {
      context.missing(_ajouteLeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, streamUrl};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      streamUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_url'],
      )!,
      ajouteLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ajoute_le'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final int sourceId;
  final String streamUrl;
  final DateTime ajouteLe;
  const FavoriteRow({
    required this.sourceId,
    required this.streamUrl,
    required this.ajouteLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<int>(sourceId);
    map['stream_url'] = Variable<String>(streamUrl);
    map['ajoute_le'] = Variable<DateTime>(ajouteLe);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      sourceId: Value(sourceId),
      streamUrl: Value(streamUrl),
      ajouteLe: Value(ajouteLe),
    );
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      sourceId: serializer.fromJson<int>(json['sourceId']),
      streamUrl: serializer.fromJson<String>(json['streamUrl']),
      ajouteLe: serializer.fromJson<DateTime>(json['ajouteLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<int>(sourceId),
      'streamUrl': serializer.toJson<String>(streamUrl),
      'ajouteLe': serializer.toJson<DateTime>(ajouteLe),
    };
  }

  FavoriteRow copyWith({
    int? sourceId,
    String? streamUrl,
    DateTime? ajouteLe,
  }) => FavoriteRow(
    sourceId: sourceId ?? this.sourceId,
    streamUrl: streamUrl ?? this.streamUrl,
    ajouteLe: ajouteLe ?? this.ajouteLe,
  );
  FavoriteRow copyWithCompanion(FavoritesCompanion data) {
    return FavoriteRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      streamUrl: data.streamUrl.present ? data.streamUrl.value : this.streamUrl,
      ajouteLe: data.ajouteLe.present ? data.ajouteLe.value : this.ajouteLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('ajouteLe: $ajouteLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, streamUrl, ajouteLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.sourceId == this.sourceId &&
          other.streamUrl == this.streamUrl &&
          other.ajouteLe == this.ajouteLe);
}

class FavoritesCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<int> sourceId;
  final Value<String> streamUrl;
  final Value<DateTime> ajouteLe;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.sourceId = const Value.absent(),
    this.streamUrl = const Value.absent(),
    this.ajouteLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required int sourceId,
    required String streamUrl,
    required DateTime ajouteLe,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       streamUrl = Value(streamUrl),
       ajouteLe = Value(ajouteLe);
  static Insertable<FavoriteRow> custom({
    Expression<int>? sourceId,
    Expression<String>? streamUrl,
    Expression<DateTime>? ajouteLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (streamUrl != null) 'stream_url': streamUrl,
      if (ajouteLe != null) 'ajoute_le': ajouteLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<int>? sourceId,
    Value<String>? streamUrl,
    Value<DateTime>? ajouteLe,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      sourceId: sourceId ?? this.sourceId,
      streamUrl: streamUrl ?? this.streamUrl,
      ajouteLe: ajouteLe ?? this.ajouteLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (streamUrl.present) {
      map['stream_url'] = Variable<String>(streamUrl.value);
    }
    if (ajouteLe.present) {
      map['ajoute_le'] = Variable<DateTime>(ajouteLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('ajouteLe: $ajouteLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoryTable extends History with TableInfo<$HistoryTable, HistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _streamUrlMeta = const VerificationMeta(
    'streamUrl',
  );
  @override
  late final GeneratedColumn<String> streamUrl = GeneratedColumn<String>(
    'stream_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vuLeMeta = const VerificationMeta('vuLe');
  @override
  late final GeneratedColumn<DateTime> vuLe = GeneratedColumn<DateTime>(
    'vu_le',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sourceId, streamUrl, vuLe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('stream_url')) {
      context.handle(
        _streamUrlMeta,
        streamUrl.isAcceptableOrUnknown(data['stream_url']!, _streamUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_streamUrlMeta);
    }
    if (data.containsKey('vu_le')) {
      context.handle(
        _vuLeMeta,
        vuLe.isAcceptableOrUnknown(data['vu_le']!, _vuLeMeta),
      );
    } else if (isInserting) {
      context.missing(_vuLeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, streamUrl};
  @override
  HistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      streamUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_url'],
      )!,
      vuLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vu_le'],
      )!,
    );
  }

  @override
  $HistoryTable createAlias(String alias) {
    return $HistoryTable(attachedDatabase, alias);
  }
}

class HistoryRow extends DataClass implements Insertable<HistoryRow> {
  final int sourceId;
  final String streamUrl;
  final DateTime vuLe;
  const HistoryRow({
    required this.sourceId,
    required this.streamUrl,
    required this.vuLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<int>(sourceId);
    map['stream_url'] = Variable<String>(streamUrl);
    map['vu_le'] = Variable<DateTime>(vuLe);
    return map;
  }

  HistoryCompanion toCompanion(bool nullToAbsent) {
    return HistoryCompanion(
      sourceId: Value(sourceId),
      streamUrl: Value(streamUrl),
      vuLe: Value(vuLe),
    );
  }

  factory HistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryRow(
      sourceId: serializer.fromJson<int>(json['sourceId']),
      streamUrl: serializer.fromJson<String>(json['streamUrl']),
      vuLe: serializer.fromJson<DateTime>(json['vuLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<int>(sourceId),
      'streamUrl': serializer.toJson<String>(streamUrl),
      'vuLe': serializer.toJson<DateTime>(vuLe),
    };
  }

  HistoryRow copyWith({int? sourceId, String? streamUrl, DateTime? vuLe}) =>
      HistoryRow(
        sourceId: sourceId ?? this.sourceId,
        streamUrl: streamUrl ?? this.streamUrl,
        vuLe: vuLe ?? this.vuLe,
      );
  HistoryRow copyWithCompanion(HistoryCompanion data) {
    return HistoryRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      streamUrl: data.streamUrl.present ? data.streamUrl.value : this.streamUrl,
      vuLe: data.vuLe.present ? data.vuLe.value : this.vuLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryRow(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('vuLe: $vuLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, streamUrl, vuLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryRow &&
          other.sourceId == this.sourceId &&
          other.streamUrl == this.streamUrl &&
          other.vuLe == this.vuLe);
}

class HistoryCompanion extends UpdateCompanion<HistoryRow> {
  final Value<int> sourceId;
  final Value<String> streamUrl;
  final Value<DateTime> vuLe;
  final Value<int> rowid;
  const HistoryCompanion({
    this.sourceId = const Value.absent(),
    this.streamUrl = const Value.absent(),
    this.vuLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoryCompanion.insert({
    required int sourceId,
    required String streamUrl,
    required DateTime vuLe,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       streamUrl = Value(streamUrl),
       vuLe = Value(vuLe);
  static Insertable<HistoryRow> custom({
    Expression<int>? sourceId,
    Expression<String>? streamUrl,
    Expression<DateTime>? vuLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (streamUrl != null) 'stream_url': streamUrl,
      if (vuLe != null) 'vu_le': vuLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoryCompanion copyWith({
    Value<int>? sourceId,
    Value<String>? streamUrl,
    Value<DateTime>? vuLe,
    Value<int>? rowid,
  }) {
    return HistoryCompanion(
      sourceId: sourceId ?? this.sourceId,
      streamUrl: streamUrl ?? this.streamUrl,
      vuLe: vuLe ?? this.vuLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (streamUrl.present) {
      map['stream_url'] = Variable<String>(streamUrl.value);
    }
    if (vuLe.present) {
      map['vu_le'] = Variable<DateTime>(vuLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('vuLe: $vuLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cleMeta = const VerificationMeta('cle');
  @override
  late final GeneratedColumn<String> cle = GeneratedColumn<String>(
    'cle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valeurMeta = const VerificationMeta('valeur');
  @override
  late final GeneratedColumn<String> valeur = GeneratedColumn<String>(
    'valeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _majLeMeta = const VerificationMeta('majLe');
  @override
  late final GeneratedColumn<DateTime> majLe = GeneratedColumn<DateTime>(
    'maj_le',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cle, valeur, majLe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cle')) {
      context.handle(
        _cleMeta,
        cle.isAcceptableOrUnknown(data['cle']!, _cleMeta),
      );
    } else if (isInserting) {
      context.missing(_cleMeta);
    }
    if (data.containsKey('valeur')) {
      context.handle(
        _valeurMeta,
        valeur.isAcceptableOrUnknown(data['valeur']!, _valeurMeta),
      );
    } else if (isInserting) {
      context.missing(_valeurMeta);
    }
    if (data.containsKey('maj_le')) {
      context.handle(
        _majLeMeta,
        majLe.isAcceptableOrUnknown(data['maj_le']!, _majLeMeta),
      );
    } else if (isInserting) {
      context.missing(_majLeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cle};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      cle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cle'],
      )!,
      valeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valeur'],
      )!,
      majLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}maj_le'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String cle;
  final String valeur;
  final DateTime majLe;
  const SettingRow({
    required this.cle,
    required this.valeur,
    required this.majLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cle'] = Variable<String>(cle);
    map['valeur'] = Variable<String>(valeur);
    map['maj_le'] = Variable<DateTime>(majLe);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      cle: Value(cle),
      valeur: Value(valeur),
      majLe: Value(majLe),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      cle: serializer.fromJson<String>(json['cle']),
      valeur: serializer.fromJson<String>(json['valeur']),
      majLe: serializer.fromJson<DateTime>(json['majLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cle': serializer.toJson<String>(cle),
      'valeur': serializer.toJson<String>(valeur),
      'majLe': serializer.toJson<DateTime>(majLe),
    };
  }

  SettingRow copyWith({String? cle, String? valeur, DateTime? majLe}) =>
      SettingRow(
        cle: cle ?? this.cle,
        valeur: valeur ?? this.valeur,
        majLe: majLe ?? this.majLe,
      );
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      cle: data.cle.present ? data.cle.value : this.cle,
      valeur: data.valeur.present ? data.valeur.value : this.valeur,
      majLe: data.majLe.present ? data.majLe.value : this.majLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur, ')
          ..write('majLe: $majLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cle, valeur, majLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.cle == this.cle &&
          other.valeur == this.valeur &&
          other.majLe == this.majLe);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> cle;
  final Value<String> valeur;
  final Value<DateTime> majLe;
  final Value<int> rowid;
  const SettingsCompanion({
    this.cle = const Value.absent(),
    this.valeur = const Value.absent(),
    this.majLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String cle,
    required String valeur,
    required DateTime majLe,
    this.rowid = const Value.absent(),
  }) : cle = Value(cle),
       valeur = Value(valeur),
       majLe = Value(majLe);
  static Insertable<SettingRow> custom({
    Expression<String>? cle,
    Expression<String>? valeur,
    Expression<DateTime>? majLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cle != null) 'cle': cle,
      if (valeur != null) 'valeur': valeur,
      if (majLe != null) 'maj_le': majLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? cle,
    Value<String>? valeur,
    Value<DateTime>? majLe,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      cle: cle ?? this.cle,
      valeur: valeur ?? this.valeur,
      majLe: majLe ?? this.majLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cle.present) {
      map['cle'] = Variable<String>(cle.value);
    }
    if (valeur.present) {
      map['valeur'] = Variable<String>(valeur.value);
    }
    if (majLe.present) {
      map['maj_le'] = Variable<DateTime>(majLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur, ')
          ..write('majLe: $majLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final ChannelsFts channelsFts = ChannelsFts(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $ChannelsTable channels = $ChannelsTable(this);
  late final Trigger channelsFtsInsert = Trigger(
    'CREATE TRIGGER channels_fts_insert AFTER INSERT ON channels BEGIN INSERT INTO channels_fts ("rowid", nom) VALUES (new.id, new.nom);END',
    'channels_fts_insert',
  );
  late final Trigger channelsFtsDelete = Trigger(
    'CREATE TRIGGER channels_fts_delete AFTER DELETE ON channels BEGIN INSERT INTO channels_fts (channels_fts, "rowid", nom) VALUES (\'delete\', old.id, old.nom);END',
    'channels_fts_delete',
  );
  late final Trigger channelsFtsUpdate = Trigger(
    'CREATE TRIGGER channels_fts_update AFTER UPDATE OF nom ON channels BEGIN INSERT INTO channels_fts (channels_fts, "rowid", nom) VALUES (\'delete\', old.id, old.nom);INSERT INTO channels_fts ("rowid", nom) VALUES (new.id, new.nom);END',
    'channels_fts_update',
  );
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $HistoryTable history = $HistoryTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index sourcesNomUnique = Index(
    'sources_nom_unique',
    'CREATE UNIQUE INDEX sources_nom_unique ON sources (nom COLLATE NOCASE)',
  );
  late final Index channelsTvgId = Index(
    'channels_tvg_id',
    'CREATE INDEX channels_tvg_id ON channels (tvg_id)',
  );
  late final Index favoritesAjouteLe = Index(
    'favorites_ajoute_le',
    'CREATE INDEX favorites_ajoute_le ON favorites (ajoute_le)',
  );
  late final Index historyVuLe = Index(
    'history_vu_le',
    'CREATE INDEX history_vu_le ON history (vu_le)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    channelsFts,
    sources,
    channels,
    channelsFtsInsert,
    channelsFtsDelete,
    channelsFtsUpdate,
    favorites,
    history,
    settings,
    sourcesNomUnique,
    channelsTvgId,
    favoritesAjouteLe,
    historyVuLe,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('channels', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'channels',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('channels_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'channels',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('channels_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'channels',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('channels_fts', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorites', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('history', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $ChannelsFtsCreateCompanionBuilder = ChannelsFtsCompanion Function({
  Value<String?> nom,
  Value<int> rowid,
});
typedef $ChannelsFtsUpdateCompanionBuilder = ChannelsFtsCompanion Function({
  Value<String?> nom,
  Value<int> rowid,
});

class $ChannelsFtsFilterComposer extends Composer<_$AppDatabase, ChannelsFts> {
  $ChannelsFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );
}

class $ChannelsFtsOrderingComposer
    extends Composer<_$AppDatabase, ChannelsFts> {
  $ChannelsFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ChannelsFtsAnnotationComposer
    extends Composer<_$AppDatabase, ChannelsFts> {
  $ChannelsFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);
}

class $ChannelsFtsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          ChannelsFts,
          ChannelsFt,
          $ChannelsFtsFilterComposer,
          $ChannelsFtsOrderingComposer,
          $ChannelsFtsAnnotationComposer,
          $ChannelsFtsCreateCompanionBuilder,
          $ChannelsFtsUpdateCompanionBuilder,
          (ChannelsFt, BaseReferences<_$AppDatabase, ChannelsFts, ChannelsFt>),
          ChannelsFt,
          PrefetchHooks Function()
        > {
  $ChannelsFtsTableManager(_$AppDatabase db, ChannelsFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ChannelsFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ChannelsFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ChannelsFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String?> nom = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ChannelsFtsCompanion(nom: nom, rowid: rowid),
          createCompanionCallback: ({
            Value<String?> nom = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ChannelsFtsCompanion.insert(nom: nom, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ChannelsFts, ChannelsFt>(table),
                  BaseReferences<_$AppDatabase, ChannelsFts, ChannelsFt>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ChannelsFtsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      ChannelsFts,
      ChannelsFt,
      $ChannelsFtsFilterComposer,
      $ChannelsFtsOrderingComposer,
      $ChannelsFtsAnnotationComposer,
      $ChannelsFtsCreateCompanionBuilder,
      $ChannelsFtsUpdateCompanionBuilder,
      (ChannelsFt, BaseReferences<_$AppDatabase, ChannelsFts, ChannelsFt>),
      ChannelsFt,
      PrefetchHooks Function()
    >;
typedef $$SourcesTableCreateCompanionBuilder = SourcesCompanion Function({
  Value<int> id,
  required String nom,
  required SourceKind type,
  required String url,
  Value<String?> epgUrl,
  Value<String?> userAgent,
  Value<String?> referer,
  Value<DateTime?> majLe,
  Value<bool> active,
});
typedef $$SourcesTableUpdateCompanionBuilder = SourcesCompanion Function({
  Value<int> id,
  Value<String> nom,
  Value<SourceKind> type,
  Value<String> url,
  Value<String?> epgUrl,
  Value<String?> userAgent,
  Value<String?> referer,
  Value<DateTime?> majLe,
  Value<bool> active,
});

final class $$SourcesTableReferences
    extends BaseReferences<_$AppDatabase, $SourcesTable, SourceRow> {
  $$SourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChannelsTable, List<ChannelRow>>
  _channelsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.channels,
    aliasName: 'sources__id__channels__source_id',
  );

  $$ChannelsTableProcessedTableManager get channelsRefs {
    final manager = $$ChannelsTableTableManager(
      $_db,
      $_db.channels,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_channelsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoritesTable, List<FavoriteRow>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: 'sources__id__favorites__source_id',
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager(
      $_db,
      $_db.favorites,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HistoryTable, List<HistoryRow>> _historyRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.history,
    aliasName: 'sources__id__history__source_id',
  );

  $$HistoryTableProcessedTableManager get historyRefs {
    final manager = $$HistoryTableTableManager(
      $_db,
      $_db.history,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_historyRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SourceKind, SourceKind, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get epgUrl => $composableBuilder(
    column: $table.epgUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> channelsRefs(
    Expression<bool> Function($$ChannelsTableFilterComposer f) f,
  ) {
    final $$ChannelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.channels,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChannelsTableFilterComposer(
            $db: $db,
            $table: $db.channels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> historyRefs(
    Expression<bool> Function($$HistoryTableFilterComposer f) f,
  ) {
    final $$HistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.history,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoryTableFilterComposer(
            $db: $db,
            $table: $db.history,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epgUrl => $composableBuilder(
    column: $table.epgUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SourceKind, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get epgUrl =>
      $composableBuilder(column: $table.epgUrl, builder: (column) => column);

  GeneratedColumn<String> get userAgent =>
      $composableBuilder(column: $table.userAgent, builder: (column) => column);

  GeneratedColumn<String> get referer =>
      $composableBuilder(column: $table.referer, builder: (column) => column);

  GeneratedColumn<DateTime> get majLe =>
      $composableBuilder(column: $table.majLe, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> channelsRefs<T extends Object>(
    Expression<T> Function($$ChannelsTableAnnotationComposer a) f,
  ) {
    final $$ChannelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.channels,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChannelsTableAnnotationComposer(
            $db: $db,
            $table: $db.channels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> historyRefs<T extends Object>(
    Expression<T> Function($$HistoryTableAnnotationComposer a) f,
  ) {
    final $$HistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.history,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.history,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourcesTable,
          SourceRow,
          $$SourcesTableFilterComposer,
          $$SourcesTableOrderingComposer,
          $$SourcesTableAnnotationComposer,
          $$SourcesTableCreateCompanionBuilder,
          $$SourcesTableUpdateCompanionBuilder,
          (SourceRow, $$SourcesTableReferences),
          SourceRow,
          PrefetchHooks Function({
            bool channelsRefs,
            bool favoritesRefs,
            bool historyRefs,
          })
        > {
  $$SourcesTableTableManager(_$AppDatabase db, $SourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<SourceKind> type = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> epgUrl = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> referer = const Value.absent(),
                Value<DateTime?> majLe = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => SourcesCompanion(
                id: id,
                nom: nom,
                type: type,
                url: url,
                epgUrl: epgUrl,
                userAgent: userAgent,
                referer: referer,
                majLe: majLe,
                active: active,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nom,
                required SourceKind type,
                required String url,
                Value<String?> epgUrl = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> referer = const Value.absent(),
                Value<DateTime?> majLe = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => SourcesCompanion.insert(
                id: id,
                nom: nom,
                type: type,
                url: url,
                epgUrl: epgUrl,
                userAgent: userAgent,
                referer: referer,
                majLe: majLe,
                active: active,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourcesTable, SourceRow>(table),
                  $$SourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                channelsRefs = false,
                favoritesRefs = false,
                historyRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (channelsRefs) db.channels,
                    if (favoritesRefs) db.favorites,
                    if (historyRefs) db.history,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (channelsRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          ChannelRow,
                          $ChannelsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._channelsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).channelsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (favoritesRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          FavoriteRow,
                          $FavoritesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._favoritesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).favoritesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (historyRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          HistoryRow,
                          $HistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._historyRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).historyRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourcesTable,
      SourceRow,
      $$SourcesTableFilterComposer,
      $$SourcesTableOrderingComposer,
      $$SourcesTableAnnotationComposer,
      $$SourcesTableCreateCompanionBuilder,
      $$SourcesTableUpdateCompanionBuilder,
      (SourceRow, $$SourcesTableReferences),
      SourceRow,
      PrefetchHooks Function({
        bool channelsRefs,
        bool favoritesRefs,
        bool historyRefs,
      })
    >;
typedef $$ChannelsTableCreateCompanionBuilder = ChannelsCompanion Function({
  Value<int> id,
  required int sourceId,
  required String streamUrl,
  required String nom,
  required String nomNormalise,
  Value<String?> tvgId,
  Value<String?> logo,
  Value<String?> groupe,
  required int position,
  Value<int?> catchupJours,
  Value<String?> userAgent,
  Value<String?> referer,
});
typedef $$ChannelsTableUpdateCompanionBuilder = ChannelsCompanion Function({
  Value<int> id,
  Value<int> sourceId,
  Value<String> streamUrl,
  Value<String> nom,
  Value<String> nomNormalise,
  Value<String?> tvgId,
  Value<String?> logo,
  Value<String?> groupe,
  Value<int> position,
  Value<int?> catchupJours,
  Value<String?> userAgent,
  Value<String?> referer,
});

final class $$ChannelsTableReferences
    extends BaseReferences<_$AppDatabase, $ChannelsTable, ChannelRow> {
  $$ChannelsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('channels__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomNormalise => $composableBuilder(
    column: $table.nomNormalise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tvgId => $composableBuilder(
    column: $table.tvgId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupe => $composableBuilder(
    column: $table.groupe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get catchupJours => $composableBuilder(
    column: $table.catchupJours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnFilters(column),
  );

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomNormalise => $composableBuilder(
    column: $table.nomNormalise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tvgId => $composableBuilder(
    column: $table.tvgId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupe => $composableBuilder(
    column: $table.groupe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get catchupJours => $composableBuilder(
    column: $table.catchupJours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referer => $composableBuilder(
    column: $table.referer,
    builder: (column) => ColumnOrderings(column),
  );

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get streamUrl =>
      $composableBuilder(column: $table.streamUrl, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get nomNormalise => $composableBuilder(
    column: $table.nomNormalise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tvgId =>
      $composableBuilder(column: $table.tvgId, builder: (column) => column);

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);

  GeneratedColumn<String> get groupe =>
      $composableBuilder(column: $table.groupe, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get catchupJours => $composableBuilder(
    column: $table.catchupJours,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userAgent =>
      $composableBuilder(column: $table.userAgent, builder: (column) => column);

  GeneratedColumn<String> get referer =>
      $composableBuilder(column: $table.referer, builder: (column) => column);

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChannelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChannelsTable,
          ChannelRow,
          $$ChannelsTableFilterComposer,
          $$ChannelsTableOrderingComposer,
          $$ChannelsTableAnnotationComposer,
          $$ChannelsTableCreateCompanionBuilder,
          $$ChannelsTableUpdateCompanionBuilder,
          (ChannelRow, $$ChannelsTableReferences),
          ChannelRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$ChannelsTableTableManager(_$AppDatabase db, $ChannelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<String> streamUrl = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String> nomNormalise = const Value.absent(),
                Value<String?> tvgId = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> groupe = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> catchupJours = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> referer = const Value.absent(),
              }) => ChannelsCompanion(
                id: id,
                sourceId: sourceId,
                streamUrl: streamUrl,
                nom: nom,
                nomNormalise: nomNormalise,
                tvgId: tvgId,
                logo: logo,
                groupe: groupe,
                position: position,
                catchupJours: catchupJours,
                userAgent: userAgent,
                referer: referer,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sourceId,
                required String streamUrl,
                required String nom,
                required String nomNormalise,
                Value<String?> tvgId = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> groupe = const Value.absent(),
                required int position,
                Value<int?> catchupJours = const Value.absent(),
                Value<String?> userAgent = const Value.absent(),
                Value<String?> referer = const Value.absent(),
              }) => ChannelsCompanion.insert(
                id: id,
                sourceId: sourceId,
                streamUrl: streamUrl,
                nom: nom,
                nomNormalise: nomNormalise,
                tvgId: tvgId,
                logo: logo,
                groupe: groupe,
                position: position,
                catchupJours: catchupJours,
                userAgent: userAgent,
                referer: referer,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChannelsTable, ChannelRow>(table),
                  $$ChannelsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$ChannelsTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$ChannelsTableReferences
                            ._sourceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChannelsTable,
      ChannelRow,
      $$ChannelsTableFilterComposer,
      $$ChannelsTableOrderingComposer,
      $$ChannelsTableAnnotationComposer,
      $$ChannelsTableCreateCompanionBuilder,
      $$ChannelsTableUpdateCompanionBuilder,
      (ChannelRow, $$ChannelsTableReferences),
      ChannelRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required int sourceId,
  required String streamUrl,
  required DateTime ajouteLe,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<int> sourceId,
  Value<String> streamUrl,
  Value<DateTime> ajouteLe,
  Value<int> rowid,
});

final class $$FavoritesTableReferences
    extends BaseReferences<_$AppDatabase, $FavoritesTable, FavoriteRow> {
  $$FavoritesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('favorites__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ajouteLe => $composableBuilder(
    column: $table.ajouteLe,
    builder: (column) => ColumnFilters(column),
  );

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ajouteLe => $composableBuilder(
    column: $table.ajouteLe,
    builder: (column) => ColumnOrderings(column),
  );

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get streamUrl =>
      $composableBuilder(column: $table.streamUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get ajouteLe =>
      $composableBuilder(column: $table.ajouteLe, builder: (column) => column);

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          FavoriteRow,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (FavoriteRow, $$FavoritesTableReferences),
          FavoriteRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sourceId = const Value.absent(),
                Value<String> streamUrl = const Value.absent(),
                Value<DateTime> ajouteLe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion(
                sourceId: sourceId,
                streamUrl: streamUrl,
                ajouteLe: ajouteLe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int sourceId,
                required String streamUrl,
                required DateTime ajouteLe,
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                sourceId: sourceId,
                streamUrl: streamUrl,
                ajouteLe: ajouteLe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, FavoriteRow>(table),
                  $$FavoritesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$FavoritesTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$FavoritesTableReferences
                            ._sourceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      FavoriteRow,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (FavoriteRow, $$FavoritesTableReferences),
      FavoriteRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$HistoryTableCreateCompanionBuilder = HistoryCompanion Function({
  required int sourceId,
  required String streamUrl,
  required DateTime vuLe,
  Value<int> rowid,
});
typedef $$HistoryTableUpdateCompanionBuilder = HistoryCompanion Function({
  Value<int> sourceId,
  Value<String> streamUrl,
  Value<DateTime> vuLe,
  Value<int> rowid,
});

final class $$HistoryTableReferences
    extends BaseReferences<_$AppDatabase, $HistoryTable, HistoryRow> {
  $$HistoryTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('history__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HistoryTableFilterComposer
    extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get vuLe => $composableBuilder(
    column: $table.vuLe,
    builder: (column) => ColumnFilters(column),
  );

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get vuLe => $composableBuilder(
    column: $table.vuLe,
    builder: (column) => ColumnOrderings(column),
  );

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get streamUrl =>
      $composableBuilder(column: $table.streamUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get vuLe =>
      $composableBuilder(column: $table.vuLe, builder: (column) => column);

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoryTable,
          HistoryRow,
          $$HistoryTableFilterComposer,
          $$HistoryTableOrderingComposer,
          $$HistoryTableAnnotationComposer,
          $$HistoryTableCreateCompanionBuilder,
          $$HistoryTableUpdateCompanionBuilder,
          (HistoryRow, $$HistoryTableReferences),
          HistoryRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$HistoryTableTableManager(_$AppDatabase db, $HistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sourceId = const Value.absent(),
                Value<String> streamUrl = const Value.absent(),
                Value<DateTime> vuLe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistoryCompanion(
                sourceId: sourceId,
                streamUrl: streamUrl,
                vuLe: vuLe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int sourceId,
                required String streamUrl,
                required DateTime vuLe,
                Value<int> rowid = const Value.absent(),
              }) => HistoryCompanion.insert(
                sourceId: sourceId,
                streamUrl: streamUrl,
                vuLe: vuLe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoryTable, HistoryRow>(table),
                  $$HistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$HistoryTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$HistoryTableReferences
                            ._sourceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoryTable,
      HistoryRow,
      $$HistoryTableFilterComposer,
      $$HistoryTableOrderingComposer,
      $$HistoryTableAnnotationComposer,
      $$HistoryTableCreateCompanionBuilder,
      $$HistoryTableUpdateCompanionBuilder,
      (HistoryRow, $$HistoryTableReferences),
      HistoryRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String cle,
  required String valeur,
  required DateTime majLe,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> cle,
  Value<String> valeur,
  Value<DateTime> majLe,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cle => $composableBuilder(
    column: $table.cle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valeur => $composableBuilder(
    column: $table.valeur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cle => $composableBuilder(
    column: $table.cle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valeur => $composableBuilder(
    column: $table.valeur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cle =>
      $composableBuilder(column: $table.cle, builder: (column) => column);

  GeneratedColumn<String> get valeur =>
      $composableBuilder(column: $table.valeur, builder: (column) => column);

  GeneratedColumn<DateTime> get majLe =>
      $composableBuilder(column: $table.majLe, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cle = const Value.absent(),
                Value<String> valeur = const Value.absent(),
                Value<DateTime> majLe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                cle: cle,
                valeur: valeur,
                majLe: majLe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cle,
                required String valeur,
                required DateTime majLe,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                cle: cle,
                valeur: valeur,
                majLe: majLe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $ChannelsFtsTableManager get channelsFts =>
      $ChannelsFtsTableManager(_db, _db.channelsFts);
  $$SourcesTableTableManager get sources =>
      $$SourcesTableTableManager(_db, _db.sources);
  $$ChannelsTableTableManager get channels =>
      $$ChannelsTableTableManager(_db, _db.channels);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$HistoryTableTableManager get history =>
      $$HistoryTableTableManager(_db, _db.history);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
