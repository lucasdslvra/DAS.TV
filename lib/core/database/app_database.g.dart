// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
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
  static const VerificationMeta _statutCompteMeta = const VerificationMeta(
    'statutCompte',
  );
  @override
  late final GeneratedColumn<String> statutCompte = GeneratedColumn<String>(
    'statut_compte',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expireLeMeta = const VerificationMeta(
    'expireLe',
  );
  @override
  late final GeneratedColumn<DateTime> expireLe = GeneratedColumn<DateTime>(
    'expire_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _connexionsMaxMeta = const VerificationMeta(
    'connexionsMax',
  );
  @override
  late final GeneratedColumn<int> connexionsMax = GeneratedColumn<int>(
    'connexions_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    statutCompte,
    expireLe,
    connexionsMax,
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
    if (data.containsKey('statut_compte')) {
      context.handle(
        _statutCompteMeta,
        statutCompte.isAcceptableOrUnknown(
          data['statut_compte']!,
          _statutCompteMeta,
        ),
      );
    }
    if (data.containsKey('expire_le')) {
      context.handle(
        _expireLeMeta,
        expireLe.isAcceptableOrUnknown(data['expire_le']!, _expireLeMeta),
      );
    }
    if (data.containsKey('connexions_max')) {
      context.handle(
        _connexionsMaxMeta,
        connexionsMax.isAcceptableOrUnknown(
          data['connexions_max']!,
          _connexionsMaxMeta,
        ),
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
      statutCompte: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut_compte'],
      ),
      expireLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expire_le'],
      ),
      connexionsMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}connexions_max'],
      ),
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

  /// Compte Xtream (US05), relu à chaque rafraîchissement : statut
  /// (`active`, `expired`, `banned`, `disabled`, `other`), date
  /// d'expiration en UTC et nombre de connexions simultanées. `null` pour
  /// une M3U, ou si le serveur ne les donne pas.
  final String? statutCompte;
  final DateTime? expireLe;
  final int? connexionsMax;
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
    this.statutCompte,
    this.expireLe,
    this.connexionsMax,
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
    if (!nullToAbsent || statutCompte != null) {
      map['statut_compte'] = Variable<String>(statutCompte);
    }
    if (!nullToAbsent || expireLe != null) {
      map['expire_le'] = Variable<DateTime>(expireLe);
    }
    if (!nullToAbsent || connexionsMax != null) {
      map['connexions_max'] = Variable<int>(connexionsMax);
    }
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
      statutCompte: statutCompte == null && nullToAbsent
          ? const Value.absent()
          : Value(statutCompte),
      expireLe: expireLe == null && nullToAbsent
          ? const Value.absent()
          : Value(expireLe),
      connexionsMax: connexionsMax == null && nullToAbsent
          ? const Value.absent()
          : Value(connexionsMax),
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
      statutCompte: serializer.fromJson<String?>(json['statutCompte']),
      expireLe: serializer.fromJson<DateTime?>(json['expireLe']),
      connexionsMax: serializer.fromJson<int?>(json['connexionsMax']),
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
      'statutCompte': serializer.toJson<String?>(statutCompte),
      'expireLe': serializer.toJson<DateTime?>(expireLe),
      'connexionsMax': serializer.toJson<int?>(connexionsMax),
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
    Value<String?> statutCompte = const Value.absent(),
    Value<DateTime?> expireLe = const Value.absent(),
    Value<int?> connexionsMax = const Value.absent(),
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
    statutCompte: statutCompte.present ? statutCompte.value : this.statutCompte,
    expireLe: expireLe.present ? expireLe.value : this.expireLe,
    connexionsMax: connexionsMax.present
        ? connexionsMax.value
        : this.connexionsMax,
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
      statutCompte: data.statutCompte.present
          ? data.statutCompte.value
          : this.statutCompte,
      expireLe: data.expireLe.present ? data.expireLe.value : this.expireLe,
      connexionsMax: data.connexionsMax.present
          ? data.connexionsMax.value
          : this.connexionsMax,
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
          ..write('active: $active, ')
          ..write('statutCompte: $statutCompte, ')
          ..write('expireLe: $expireLe, ')
          ..write('connexionsMax: $connexionsMax')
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
    statutCompte,
    expireLe,
    connexionsMax,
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
          other.active == this.active &&
          other.statutCompte == this.statutCompte &&
          other.expireLe == this.expireLe &&
          other.connexionsMax == this.connexionsMax);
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
  final Value<String?> statutCompte;
  final Value<DateTime?> expireLe;
  final Value<int?> connexionsMax;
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
    this.statutCompte = const Value.absent(),
    this.expireLe = const Value.absent(),
    this.connexionsMax = const Value.absent(),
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
    this.statutCompte = const Value.absent(),
    this.expireLe = const Value.absent(),
    this.connexionsMax = const Value.absent(),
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
    Expression<String>? statutCompte,
    Expression<DateTime>? expireLe,
    Expression<int>? connexionsMax,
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
      if (statutCompte != null) 'statut_compte': statutCompte,
      if (expireLe != null) 'expire_le': expireLe,
      if (connexionsMax != null) 'connexions_max': connexionsMax,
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
    Value<String?>? statutCompte,
    Value<DateTime?>? expireLe,
    Value<int?>? connexionsMax,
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
      statutCompte: statutCompte ?? this.statutCompte,
      expireLe: expireLe ?? this.expireLe,
      connexionsMax: connexionsMax ?? this.connexionsMax,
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
    if (statutCompte.present) {
      map['statut_compte'] = Variable<String>(statutCompte.value);
    }
    if (expireLe.present) {
      map['expire_le'] = Variable<DateTime>(expireLe.value);
    }
    if (connexionsMax.present) {
      map['connexions_max'] = Variable<int>(connexionsMax.value);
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
          ..write('active: $active, ')
          ..write('statutCompte: $statutCompte, ')
          ..write('expireLe: $expireLe, ')
          ..write('connexionsMax: $connexionsMax')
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
  static const VerificationMeta _cleEpgMeta = const VerificationMeta('cleEpg');
  @override
  late final GeneratedColumn<String> cleEpg = GeneratedColumn<String>(
    'cle_epg',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _epgChannelIdMeta = const VerificationMeta(
    'epgChannelId',
  );
  @override
  late final GeneratedColumn<int> epgChannelId = GeneratedColumn<int>(
    'epg_channel_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    cleEpg,
    epgChannelId,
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
    if (data.containsKey('cle_epg')) {
      context.handle(
        _cleEpgMeta,
        cleEpg.isAcceptableOrUnknown(data['cle_epg']!, _cleEpgMeta),
      );
    }
    if (data.containsKey('epg_channel_id')) {
      context.handle(
        _epgChannelIdMeta,
        epgChannelId.isAcceptableOrUnknown(
          data['epg_channel_id']!,
          _epgChannelIdMeta,
        ),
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
      cleEpg: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cle_epg'],
      ),
      epgChannelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}epg_channel_id'],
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
  final String? cleEpg;
  final int? epgChannelId;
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
    this.cleEpg,
    this.epgChannelId,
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
    if (!nullToAbsent || cleEpg != null) {
      map['cle_epg'] = Variable<String>(cleEpg);
    }
    if (!nullToAbsent || epgChannelId != null) {
      map['epg_channel_id'] = Variable<int>(epgChannelId);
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
      cleEpg: cleEpg == null && nullToAbsent
          ? const Value.absent()
          : Value(cleEpg),
      epgChannelId: epgChannelId == null && nullToAbsent
          ? const Value.absent()
          : Value(epgChannelId),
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
      cleEpg: serializer.fromJson<String?>(json['cleEpg']),
      epgChannelId: serializer.fromJson<int?>(json['epgChannelId']),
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
      'cleEpg': serializer.toJson<String?>(cleEpg),
      'epgChannelId': serializer.toJson<int?>(epgChannelId),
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
    Value<String?> cleEpg = const Value.absent(),
    Value<int?> epgChannelId = const Value.absent(),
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
    cleEpg: cleEpg.present ? cleEpg.value : this.cleEpg,
    epgChannelId: epgChannelId.present ? epgChannelId.value : this.epgChannelId,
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
      cleEpg: data.cleEpg.present ? data.cleEpg.value : this.cleEpg,
      epgChannelId: data.epgChannelId.present
          ? data.epgChannelId.value
          : this.epgChannelId,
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
          ..write('referer: $referer, ')
          ..write('cleEpg: $cleEpg, ')
          ..write('epgChannelId: $epgChannelId')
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
    cleEpg,
    epgChannelId,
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
          other.referer == this.referer &&
          other.cleEpg == this.cleEpg &&
          other.epgChannelId == this.epgChannelId);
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
  final Value<String?> cleEpg;
  final Value<int?> epgChannelId;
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
    this.cleEpg = const Value.absent(),
    this.epgChannelId = const Value.absent(),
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
    this.cleEpg = const Value.absent(),
    this.epgChannelId = const Value.absent(),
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
    Expression<String>? cleEpg,
    Expression<int>? epgChannelId,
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
      if (cleEpg != null) 'cle_epg': cleEpg,
      if (epgChannelId != null) 'epg_channel_id': epgChannelId,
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
    Value<String?>? cleEpg,
    Value<int?>? epgChannelId,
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
      cleEpg: cleEpg ?? this.cleEpg,
      epgChannelId: epgChannelId ?? this.epgChannelId,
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
    if (cleEpg.present) {
      map['cle_epg'] = Variable<String>(cleEpg.value);
    }
    if (epgChannelId.present) {
      map['epg_channel_id'] = Variable<int>(epgChannelId.value);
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
          ..write('referer: $referer, ')
          ..write('cleEpg: $cleEpg, ')
          ..write('epgChannelId: $epgChannelId')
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

class $EpgChannelsTable extends EpgChannels
    with TableInfo<$EpgChannelsTable, EpgChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpgChannelsTable(this.attachedDatabase, [this._alias]);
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
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tvgIdMeta = const VerificationMeta('tvgId');
  @override
  late final GeneratedColumn<String> tvgId = GeneratedColumn<String>(
    'tvg_id',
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
  static const VerificationMeta _cleMeta = const VerificationMeta('cle');
  @override
  late final GeneratedColumn<String> cle = GeneratedColumn<String>(
    'cle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sourceId, tvgId, nom, logo, cle];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'epg_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpgChannelRow> instance, {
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
    }
    if (data.containsKey('tvg_id')) {
      context.handle(
        _tvgIdMeta,
        tvgId.isAcceptableOrUnknown(data['tvg_id']!, _tvgIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tvgIdMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    if (data.containsKey('cle')) {
      context.handle(
        _cleMeta,
        cle.isAcceptableOrUnknown(data['cle']!, _cleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EpgChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpgChannelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      ),
      tvgId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tvg_id'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      ),
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo'],
      ),
      cle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cle'],
      ),
    );
  }

  @override
  $EpgChannelsTable createAlias(String alias) {
    return $EpgChannelsTable(attachedDatabase, alias);
  }
}

class EpgChannelRow extends DataClass implements Insertable<EpgChannelRow> {
  final int id;
  final int? sourceId;

  /// Attribut `id` de `<channel>`, rapproché de `channels.tvg_id`.
  final String tvgId;
  final String? nom;
  final String? logo;

  /// Clé RG3 de [nom] (`epgNameKey`, US04), rapprochée de
  /// `channels.cle_epg` quand le `tvg-id` ne suffit pas.
  final String? cle;
  const EpgChannelRow({
    required this.id,
    this.sourceId,
    required this.tvgId,
    this.nom,
    this.logo,
    this.cle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<int>(sourceId);
    }
    map['tvg_id'] = Variable<String>(tvgId);
    if (!nullToAbsent || nom != null) {
      map['nom'] = Variable<String>(nom);
    }
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<String>(logo);
    }
    if (!nullToAbsent || cle != null) {
      map['cle'] = Variable<String>(cle);
    }
    return map;
  }

  EpgChannelsCompanion toCompanion(bool nullToAbsent) {
    return EpgChannelsCompanion(
      id: Value(id),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      tvgId: Value(tvgId),
      nom: nom == null && nullToAbsent ? const Value.absent() : Value(nom),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
      cle: cle == null && nullToAbsent ? const Value.absent() : Value(cle),
    );
  }

  factory EpgChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EpgChannelRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<int?>(json['sourceId']),
      tvgId: serializer.fromJson<String>(json['tvgId']),
      nom: serializer.fromJson<String?>(json['nom']),
      logo: serializer.fromJson<String?>(json['logo']),
      cle: serializer.fromJson<String?>(json['cle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<int?>(sourceId),
      'tvgId': serializer.toJson<String>(tvgId),
      'nom': serializer.toJson<String?>(nom),
      'logo': serializer.toJson<String?>(logo),
      'cle': serializer.toJson<String?>(cle),
    };
  }

  EpgChannelRow copyWith({
    int? id,
    Value<int?> sourceId = const Value.absent(),
    String? tvgId,
    Value<String?> nom = const Value.absent(),
    Value<String?> logo = const Value.absent(),
    Value<String?> cle = const Value.absent(),
  }) => EpgChannelRow(
    id: id ?? this.id,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    tvgId: tvgId ?? this.tvgId,
    nom: nom.present ? nom.value : this.nom,
    logo: logo.present ? logo.value : this.logo,
    cle: cle.present ? cle.value : this.cle,
  );
  EpgChannelRow copyWithCompanion(EpgChannelsCompanion data) {
    return EpgChannelRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      tvgId: data.tvgId.present ? data.tvgId.value : this.tvgId,
      nom: data.nom.present ? data.nom.value : this.nom,
      logo: data.logo.present ? data.logo.value : this.logo,
      cle: data.cle.present ? data.cle.value : this.cle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EpgChannelRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('tvgId: $tvgId, ')
          ..write('nom: $nom, ')
          ..write('logo: $logo, ')
          ..write('cle: $cle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sourceId, tvgId, nom, logo, cle);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EpgChannelRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.tvgId == this.tvgId &&
          other.nom == this.nom &&
          other.logo == this.logo &&
          other.cle == this.cle);
}

class EpgChannelsCompanion extends UpdateCompanion<EpgChannelRow> {
  final Value<int> id;
  final Value<int?> sourceId;
  final Value<String> tvgId;
  final Value<String?> nom;
  final Value<String?> logo;
  final Value<String?> cle;
  const EpgChannelsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.tvgId = const Value.absent(),
    this.nom = const Value.absent(),
    this.logo = const Value.absent(),
    this.cle = const Value.absent(),
  });
  EpgChannelsCompanion.insert({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    required String tvgId,
    this.nom = const Value.absent(),
    this.logo = const Value.absent(),
    this.cle = const Value.absent(),
  }) : tvgId = Value(tvgId);
  static Insertable<EpgChannelRow> custom({
    Expression<int>? id,
    Expression<int>? sourceId,
    Expression<String>? tvgId,
    Expression<String>? nom,
    Expression<String>? logo,
    Expression<String>? cle,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (tvgId != null) 'tvg_id': tvgId,
      if (nom != null) 'nom': nom,
      if (logo != null) 'logo': logo,
      if (cle != null) 'cle': cle,
    });
  }

  EpgChannelsCompanion copyWith({
    Value<int>? id,
    Value<int?>? sourceId,
    Value<String>? tvgId,
    Value<String?>? nom,
    Value<String?>? logo,
    Value<String?>? cle,
  }) {
    return EpgChannelsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      tvgId: tvgId ?? this.tvgId,
      nom: nom ?? this.nom,
      logo: logo ?? this.logo,
      cle: cle ?? this.cle,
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
    if (tvgId.present) {
      map['tvg_id'] = Variable<String>(tvgId.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (logo.present) {
      map['logo'] = Variable<String>(logo.value);
    }
    if (cle.present) {
      map['cle'] = Variable<String>(cle.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpgChannelsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('tvgId: $tvgId, ')
          ..write('nom: $nom, ')
          ..write('logo: $logo, ')
          ..write('cle: $cle')
          ..write(')'))
        .toString();
  }
}

class $ProgrammesTable extends Programmes
    with TableInfo<$ProgrammesTable, ProgrammeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgrammesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _epgChannelIdMeta = const VerificationMeta(
    'epgChannelId',
  );
  @override
  late final GeneratedColumn<int> epgChannelId = GeneratedColumn<int>(
    'epg_channel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES epg_channels (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _debutUtcMeta = const VerificationMeta(
    'debutUtc',
  );
  @override
  late final GeneratedColumn<DateTime> debutUtc = GeneratedColumn<DateTime>(
    'debut_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finUtcMeta = const VerificationMeta('finUtc');
  @override
  late final GeneratedColumn<DateTime> finUtc = GeneratedColumn<DateTime>(
    'fin_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titreMeta = const VerificationMeta('titre');
  @override
  late final GeneratedColumn<String> titre = GeneratedColumn<String>(
    'titre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categorieMeta = const VerificationMeta(
    'categorie',
  );
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
    'categorie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titreNormaliseMeta = const VerificationMeta(
    'titreNormalise',
  );
  @override
  late final GeneratedColumn<String> titreNormalise = GeneratedColumn<String>(
    'titre_normalise',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    epgChannelId,
    debutUtc,
    finUtc,
    titre,
    description,
    categorie,
    image,
    titreNormalise,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'programmes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgrammeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('epg_channel_id')) {
      context.handle(
        _epgChannelIdMeta,
        epgChannelId.isAcceptableOrUnknown(
          data['epg_channel_id']!,
          _epgChannelIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_epgChannelIdMeta);
    }
    if (data.containsKey('debut_utc')) {
      context.handle(
        _debutUtcMeta,
        debutUtc.isAcceptableOrUnknown(data['debut_utc']!, _debutUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_debutUtcMeta);
    }
    if (data.containsKey('fin_utc')) {
      context.handle(
        _finUtcMeta,
        finUtc.isAcceptableOrUnknown(data['fin_utc']!, _finUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_finUtcMeta);
    }
    if (data.containsKey('titre')) {
      context.handle(
        _titreMeta,
        titre.isAcceptableOrUnknown(data['titre']!, _titreMeta),
      );
    } else if (isInserting) {
      context.missing(_titreMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('categorie')) {
      context.handle(
        _categorieMeta,
        categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('titre_normalise')) {
      context.handle(
        _titreNormaliseMeta,
        titreNormalise.isAcceptableOrUnknown(
          data['titre_normalise']!,
          _titreNormaliseMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProgrammeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgrammeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      epgChannelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}epg_channel_id'],
      )!,
      debutUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}debut_utc'],
      )!,
      finUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fin_utc'],
      )!,
      titre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      categorie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categorie'],
      ),
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      titreNormalise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre_normalise'],
      ),
    );
  }

  @override
  $ProgrammesTable createAlias(String alias) {
    return $ProgrammesTable(attachedDatabase, alias);
  }
}

class ProgrammeRow extends DataClass implements Insertable<ProgrammeRow> {
  final int id;
  final int epgChannelId;
  final DateTime debutUtc;
  final DateTime finUtc;
  final String titre;
  final String? description;
  final String? categorie;
  final String? image;

  /// [titre] passé par `normalizeName`, pour la recherche (US04).
  final String? titreNormalise;
  const ProgrammeRow({
    required this.id,
    required this.epgChannelId,
    required this.debutUtc,
    required this.finUtc,
    required this.titre,
    this.description,
    this.categorie,
    this.image,
    this.titreNormalise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['epg_channel_id'] = Variable<int>(epgChannelId);
    map['debut_utc'] = Variable<DateTime>(debutUtc);
    map['fin_utc'] = Variable<DateTime>(finUtc);
    map['titre'] = Variable<String>(titre);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || categorie != null) {
      map['categorie'] = Variable<String>(categorie);
    }
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || titreNormalise != null) {
      map['titre_normalise'] = Variable<String>(titreNormalise);
    }
    return map;
  }

  ProgrammesCompanion toCompanion(bool nullToAbsent) {
    return ProgrammesCompanion(
      id: Value(id),
      epgChannelId: Value(epgChannelId),
      debutUtc: Value(debutUtc),
      finUtc: Value(finUtc),
      titre: Value(titre),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      categorie: categorie == null && nullToAbsent
          ? const Value.absent()
          : Value(categorie),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      titreNormalise: titreNormalise == null && nullToAbsent
          ? const Value.absent()
          : Value(titreNormalise),
    );
  }

  factory ProgrammeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgrammeRow(
      id: serializer.fromJson<int>(json['id']),
      epgChannelId: serializer.fromJson<int>(json['epgChannelId']),
      debutUtc: serializer.fromJson<DateTime>(json['debutUtc']),
      finUtc: serializer.fromJson<DateTime>(json['finUtc']),
      titre: serializer.fromJson<String>(json['titre']),
      description: serializer.fromJson<String?>(json['description']),
      categorie: serializer.fromJson<String?>(json['categorie']),
      image: serializer.fromJson<String?>(json['image']),
      titreNormalise: serializer.fromJson<String?>(json['titreNormalise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'epgChannelId': serializer.toJson<int>(epgChannelId),
      'debutUtc': serializer.toJson<DateTime>(debutUtc),
      'finUtc': serializer.toJson<DateTime>(finUtc),
      'titre': serializer.toJson<String>(titre),
      'description': serializer.toJson<String?>(description),
      'categorie': serializer.toJson<String?>(categorie),
      'image': serializer.toJson<String?>(image),
      'titreNormalise': serializer.toJson<String?>(titreNormalise),
    };
  }

  ProgrammeRow copyWith({
    int? id,
    int? epgChannelId,
    DateTime? debutUtc,
    DateTime? finUtc,
    String? titre,
    Value<String?> description = const Value.absent(),
    Value<String?> categorie = const Value.absent(),
    Value<String?> image = const Value.absent(),
    Value<String?> titreNormalise = const Value.absent(),
  }) => ProgrammeRow(
    id: id ?? this.id,
    epgChannelId: epgChannelId ?? this.epgChannelId,
    debutUtc: debutUtc ?? this.debutUtc,
    finUtc: finUtc ?? this.finUtc,
    titre: titre ?? this.titre,
    description: description.present ? description.value : this.description,
    categorie: categorie.present ? categorie.value : this.categorie,
    image: image.present ? image.value : this.image,
    titreNormalise: titreNormalise.present
        ? titreNormalise.value
        : this.titreNormalise,
  );
  ProgrammeRow copyWithCompanion(ProgrammesCompanion data) {
    return ProgrammeRow(
      id: data.id.present ? data.id.value : this.id,
      epgChannelId: data.epgChannelId.present
          ? data.epgChannelId.value
          : this.epgChannelId,
      debutUtc: data.debutUtc.present ? data.debutUtc.value : this.debutUtc,
      finUtc: data.finUtc.present ? data.finUtc.value : this.finUtc,
      titre: data.titre.present ? data.titre.value : this.titre,
      description: data.description.present
          ? data.description.value
          : this.description,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      image: data.image.present ? data.image.value : this.image,
      titreNormalise: data.titreNormalise.present
          ? data.titreNormalise.value
          : this.titreNormalise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgrammeRow(')
          ..write('id: $id, ')
          ..write('epgChannelId: $epgChannelId, ')
          ..write('debutUtc: $debutUtc, ')
          ..write('finUtc: $finUtc, ')
          ..write('titre: $titre, ')
          ..write('description: $description, ')
          ..write('categorie: $categorie, ')
          ..write('image: $image, ')
          ..write('titreNormalise: $titreNormalise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    epgChannelId,
    debutUtc,
    finUtc,
    titre,
    description,
    categorie,
    image,
    titreNormalise,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgrammeRow &&
          other.id == this.id &&
          other.epgChannelId == this.epgChannelId &&
          other.debutUtc == this.debutUtc &&
          other.finUtc == this.finUtc &&
          other.titre == this.titre &&
          other.description == this.description &&
          other.categorie == this.categorie &&
          other.image == this.image &&
          other.titreNormalise == this.titreNormalise);
}

class ProgrammesCompanion extends UpdateCompanion<ProgrammeRow> {
  final Value<int> id;
  final Value<int> epgChannelId;
  final Value<DateTime> debutUtc;
  final Value<DateTime> finUtc;
  final Value<String> titre;
  final Value<String?> description;
  final Value<String?> categorie;
  final Value<String?> image;
  final Value<String?> titreNormalise;
  const ProgrammesCompanion({
    this.id = const Value.absent(),
    this.epgChannelId = const Value.absent(),
    this.debutUtc = const Value.absent(),
    this.finUtc = const Value.absent(),
    this.titre = const Value.absent(),
    this.description = const Value.absent(),
    this.categorie = const Value.absent(),
    this.image = const Value.absent(),
    this.titreNormalise = const Value.absent(),
  });
  ProgrammesCompanion.insert({
    this.id = const Value.absent(),
    required int epgChannelId,
    required DateTime debutUtc,
    required DateTime finUtc,
    required String titre,
    this.description = const Value.absent(),
    this.categorie = const Value.absent(),
    this.image = const Value.absent(),
    this.titreNormalise = const Value.absent(),
  }) : epgChannelId = Value(epgChannelId),
       debutUtc = Value(debutUtc),
       finUtc = Value(finUtc),
       titre = Value(titre);
  static Insertable<ProgrammeRow> custom({
    Expression<int>? id,
    Expression<int>? epgChannelId,
    Expression<DateTime>? debutUtc,
    Expression<DateTime>? finUtc,
    Expression<String>? titre,
    Expression<String>? description,
    Expression<String>? categorie,
    Expression<String>? image,
    Expression<String>? titreNormalise,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (epgChannelId != null) 'epg_channel_id': epgChannelId,
      if (debutUtc != null) 'debut_utc': debutUtc,
      if (finUtc != null) 'fin_utc': finUtc,
      if (titre != null) 'titre': titre,
      if (description != null) 'description': description,
      if (categorie != null) 'categorie': categorie,
      if (image != null) 'image': image,
      if (titreNormalise != null) 'titre_normalise': titreNormalise,
    });
  }

  ProgrammesCompanion copyWith({
    Value<int>? id,
    Value<int>? epgChannelId,
    Value<DateTime>? debutUtc,
    Value<DateTime>? finUtc,
    Value<String>? titre,
    Value<String?>? description,
    Value<String?>? categorie,
    Value<String?>? image,
    Value<String?>? titreNormalise,
  }) {
    return ProgrammesCompanion(
      id: id ?? this.id,
      epgChannelId: epgChannelId ?? this.epgChannelId,
      debutUtc: debutUtc ?? this.debutUtc,
      finUtc: finUtc ?? this.finUtc,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      categorie: categorie ?? this.categorie,
      image: image ?? this.image,
      titreNormalise: titreNormalise ?? this.titreNormalise,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (epgChannelId.present) {
      map['epg_channel_id'] = Variable<int>(epgChannelId.value);
    }
    if (debutUtc.present) {
      map['debut_utc'] = Variable<DateTime>(debutUtc.value);
    }
    if (finUtc.present) {
      map['fin_utc'] = Variable<DateTime>(finUtc.value);
    }
    if (titre.present) {
      map['titre'] = Variable<String>(titre.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (titreNormalise.present) {
      map['titre_normalise'] = Variable<String>(titreNormalise.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgrammesCompanion(')
          ..write('id: $id, ')
          ..write('epgChannelId: $epgChannelId, ')
          ..write('debutUtc: $debutUtc, ')
          ..write('finUtc: $finUtc, ')
          ..write('titre: $titre, ')
          ..write('description: $description, ')
          ..write('categorie: $categorie, ')
          ..write('image: $image, ')
          ..write('titreNormalise: $titreNormalise')
          ..write(')'))
        .toString();
  }
}

class $VodItemsTable extends VodItems
    with TableInfo<$VodItemsTable, VodItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VodItemsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<VodKind, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<VodKind>($VodItemsTable.$convertertype);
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
  static const VerificationMeta _titreMeta = const VerificationMeta('titre');
  @override
  late final GeneratedColumn<String> titre = GeneratedColumn<String>(
    'titre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titreNormaliseMeta = const VerificationMeta(
    'titreNormalise',
  );
  @override
  late final GeneratedColumn<String> titreNormalise = GeneratedColumn<String>(
    'titre_normalise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _afficheMeta = const VerificationMeta(
    'affiche',
  );
  @override
  late final GeneratedColumn<String> affiche = GeneratedColumn<String>(
    'affiche',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categorieMeta = const VerificationMeta(
    'categorie',
  );
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
    'categorie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anneeMeta = const VerificationMeta('annee');
  @override
  late final GeneratedColumn<int> annee = GeneratedColumn<int>(
    'annee',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dureeSMeta = const VerificationMeta('dureeS');
  @override
  late final GeneratedColumn<int> dureeS = GeneratedColumn<int>(
    'duree_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<double> note = GeneratedColumn<double>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extensionMeta = const VerificationMeta(
    'extension',
  );
  @override
  late final GeneratedColumn<String> extension = GeneratedColumn<String>(
    'extension',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<int> seriesId = GeneratedColumn<int>(
    'series_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saisonMeta = const VerificationMeta('saison');
  @override
  late final GeneratedColumn<int> saison = GeneratedColumn<int>(
    'saison',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeMeta = const VerificationMeta(
    'episode',
  );
  @override
  late final GeneratedColumn<int> episode = GeneratedColumn<int>(
    'episode',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualiteMeta = const VerificationMeta(
    'qualite',
  );
  @override
  late final GeneratedColumn<String> qualite = GeneratedColumn<String>(
    'qualite',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortieLeMeta = const VerificationMeta(
    'sortieLe',
  );
  @override
  late final GeneratedColumn<DateTime> sortieLe = GeneratedColumn<DateTime>(
    'sortie_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ajouteLeMeta = const VerificationMeta(
    'ajouteLe',
  );
  @override
  late final GeneratedColumn<DateTime> ajouteLe = GeneratedColumn<DateTime>(
    'ajoute_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    type,
    streamUrl,
    titre,
    titreNormalise,
    affiche,
    categorie,
    annee,
    dureeS,
    note,
    extension,
    seriesId,
    saison,
    episode,
    genres,
    qualite,
    sortieLe,
    ajouteLe,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vod_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<VodItemRow> instance, {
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
    if (data.containsKey('titre')) {
      context.handle(
        _titreMeta,
        titre.isAcceptableOrUnknown(data['titre']!, _titreMeta),
      );
    } else if (isInserting) {
      context.missing(_titreMeta);
    }
    if (data.containsKey('titre_normalise')) {
      context.handle(
        _titreNormaliseMeta,
        titreNormalise.isAcceptableOrUnknown(
          data['titre_normalise']!,
          _titreNormaliseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titreNormaliseMeta);
    }
    if (data.containsKey('affiche')) {
      context.handle(
        _afficheMeta,
        affiche.isAcceptableOrUnknown(data['affiche']!, _afficheMeta),
      );
    }
    if (data.containsKey('categorie')) {
      context.handle(
        _categorieMeta,
        categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta),
      );
    }
    if (data.containsKey('annee')) {
      context.handle(
        _anneeMeta,
        annee.isAcceptableOrUnknown(data['annee']!, _anneeMeta),
      );
    }
    if (data.containsKey('duree_s')) {
      context.handle(
        _dureeSMeta,
        dureeS.isAcceptableOrUnknown(data['duree_s']!, _dureeSMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('extension')) {
      context.handle(
        _extensionMeta,
        extension.isAcceptableOrUnknown(data['extension']!, _extensionMeta),
      );
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    }
    if (data.containsKey('saison')) {
      context.handle(
        _saisonMeta,
        saison.isAcceptableOrUnknown(data['saison']!, _saisonMeta),
      );
    }
    if (data.containsKey('episode')) {
      context.handle(
        _episodeMeta,
        episode.isAcceptableOrUnknown(data['episode']!, _episodeMeta),
      );
    }
    if (data.containsKey('genres')) {
      context.handle(
        _genresMeta,
        genres.isAcceptableOrUnknown(data['genres']!, _genresMeta),
      );
    }
    if (data.containsKey('qualite')) {
      context.handle(
        _qualiteMeta,
        qualite.isAcceptableOrUnknown(data['qualite']!, _qualiteMeta),
      );
    }
    if (data.containsKey('sortie_le')) {
      context.handle(
        _sortieLeMeta,
        sortieLe.isAcceptableOrUnknown(data['sortie_le']!, _sortieLeMeta),
      );
    }
    if (data.containsKey('ajoute_le')) {
      context.handle(
        _ajouteLeMeta,
        ajouteLe.isAcceptableOrUnknown(data['ajoute_le']!, _ajouteLeMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, streamUrl},
  ];
  @override
  VodItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VodItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      type: $VodItemsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      streamUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_url'],
      )!,
      titre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre'],
      )!,
      titreNormalise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre_normalise'],
      )!,
      affiche: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}affiche'],
      ),
      categorie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categorie'],
      ),
      annee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annee'],
      ),
      dureeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duree_s'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}note'],
      ),
      extension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extension'],
      ),
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}series_id'],
      ),
      saison: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saison'],
      ),
      episode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode'],
      ),
      genres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres'],
      ),
      qualite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qualite'],
      ),
      sortieLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sortie_le'],
      ),
      ajouteLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ajoute_le'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $VodItemsTable createAlias(String alias) {
    return $VodItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<VodKind, String, String> $convertertype =
      const EnumNameConverter<VodKind>(VodKind.values);
}

class VodItemRow extends DataClass implements Insertable<VodItemRow> {
  final int id;
  final int sourceId;
  final VodKind type;
  final String streamUrl;
  final String titre;
  final String titreNormalise;
  final String? affiche;
  final String? categorie;
  final int? annee;
  final int? dureeS;

  /// Note sur 10.
  final double? note;

  /// Extension du conteneur (`mkv`, `mp4`…).
  final String? extension;

  /// Série de l'épisode (`series.id`, US07). Pas de clé étrangère : la
  /// colonne date du schéma v6 ; la série et ses épisodes partent ensemble
  /// à l'import (`DriftPlaylistImporter`).
  final int? seriesId;
  final int? saison;
  final int? episode;

  /// Genres reconnus, entourés de virgules (`,drame,thriller,`).
  final String? genres;
  final String? qualite;
  final DateTime? sortieLe;
  final DateTime? ajouteLe;
  final int position;
  const VodItemRow({
    required this.id,
    required this.sourceId,
    required this.type,
    required this.streamUrl,
    required this.titre,
    required this.titreNormalise,
    this.affiche,
    this.categorie,
    this.annee,
    this.dureeS,
    this.note,
    this.extension,
    this.seriesId,
    this.saison,
    this.episode,
    this.genres,
    this.qualite,
    this.sortieLe,
    this.ajouteLe,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<int>(sourceId);
    {
      map['type'] = Variable<String>($VodItemsTable.$convertertype.toSql(type));
    }
    map['stream_url'] = Variable<String>(streamUrl);
    map['titre'] = Variable<String>(titre);
    map['titre_normalise'] = Variable<String>(titreNormalise);
    if (!nullToAbsent || affiche != null) {
      map['affiche'] = Variable<String>(affiche);
    }
    if (!nullToAbsent || categorie != null) {
      map['categorie'] = Variable<String>(categorie);
    }
    if (!nullToAbsent || annee != null) {
      map['annee'] = Variable<int>(annee);
    }
    if (!nullToAbsent || dureeS != null) {
      map['duree_s'] = Variable<int>(dureeS);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<double>(note);
    }
    if (!nullToAbsent || extension != null) {
      map['extension'] = Variable<String>(extension);
    }
    if (!nullToAbsent || seriesId != null) {
      map['series_id'] = Variable<int>(seriesId);
    }
    if (!nullToAbsent || saison != null) {
      map['saison'] = Variable<int>(saison);
    }
    if (!nullToAbsent || episode != null) {
      map['episode'] = Variable<int>(episode);
    }
    if (!nullToAbsent || genres != null) {
      map['genres'] = Variable<String>(genres);
    }
    if (!nullToAbsent || qualite != null) {
      map['qualite'] = Variable<String>(qualite);
    }
    if (!nullToAbsent || sortieLe != null) {
      map['sortie_le'] = Variable<DateTime>(sortieLe);
    }
    if (!nullToAbsent || ajouteLe != null) {
      map['ajoute_le'] = Variable<DateTime>(ajouteLe);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  VodItemsCompanion toCompanion(bool nullToAbsent) {
    return VodItemsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      type: Value(type),
      streamUrl: Value(streamUrl),
      titre: Value(titre),
      titreNormalise: Value(titreNormalise),
      affiche: affiche == null && nullToAbsent
          ? const Value.absent()
          : Value(affiche),
      categorie: categorie == null && nullToAbsent
          ? const Value.absent()
          : Value(categorie),
      annee: annee == null && nullToAbsent
          ? const Value.absent()
          : Value(annee),
      dureeS: dureeS == null && nullToAbsent
          ? const Value.absent()
          : Value(dureeS),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      extension: extension == null && nullToAbsent
          ? const Value.absent()
          : Value(extension),
      seriesId: seriesId == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesId),
      saison: saison == null && nullToAbsent
          ? const Value.absent()
          : Value(saison),
      episode: episode == null && nullToAbsent
          ? const Value.absent()
          : Value(episode),
      genres: genres == null && nullToAbsent
          ? const Value.absent()
          : Value(genres),
      qualite: qualite == null && nullToAbsent
          ? const Value.absent()
          : Value(qualite),
      sortieLe: sortieLe == null && nullToAbsent
          ? const Value.absent()
          : Value(sortieLe),
      ajouteLe: ajouteLe == null && nullToAbsent
          ? const Value.absent()
          : Value(ajouteLe),
      position: Value(position),
    );
  }

  factory VodItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VodItemRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<int>(json['sourceId']),
      type: $VodItemsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      streamUrl: serializer.fromJson<String>(json['streamUrl']),
      titre: serializer.fromJson<String>(json['titre']),
      titreNormalise: serializer.fromJson<String>(json['titreNormalise']),
      affiche: serializer.fromJson<String?>(json['affiche']),
      categorie: serializer.fromJson<String?>(json['categorie']),
      annee: serializer.fromJson<int?>(json['annee']),
      dureeS: serializer.fromJson<int?>(json['dureeS']),
      note: serializer.fromJson<double?>(json['note']),
      extension: serializer.fromJson<String?>(json['extension']),
      seriesId: serializer.fromJson<int?>(json['seriesId']),
      saison: serializer.fromJson<int?>(json['saison']),
      episode: serializer.fromJson<int?>(json['episode']),
      genres: serializer.fromJson<String?>(json['genres']),
      qualite: serializer.fromJson<String?>(json['qualite']),
      sortieLe: serializer.fromJson<DateTime?>(json['sortieLe']),
      ajouteLe: serializer.fromJson<DateTime?>(json['ajouteLe']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<int>(sourceId),
      'type': serializer.toJson<String>(
        $VodItemsTable.$convertertype.toJson(type),
      ),
      'streamUrl': serializer.toJson<String>(streamUrl),
      'titre': serializer.toJson<String>(titre),
      'titreNormalise': serializer.toJson<String>(titreNormalise),
      'affiche': serializer.toJson<String?>(affiche),
      'categorie': serializer.toJson<String?>(categorie),
      'annee': serializer.toJson<int?>(annee),
      'dureeS': serializer.toJson<int?>(dureeS),
      'note': serializer.toJson<double?>(note),
      'extension': serializer.toJson<String?>(extension),
      'seriesId': serializer.toJson<int?>(seriesId),
      'saison': serializer.toJson<int?>(saison),
      'episode': serializer.toJson<int?>(episode),
      'genres': serializer.toJson<String?>(genres),
      'qualite': serializer.toJson<String?>(qualite),
      'sortieLe': serializer.toJson<DateTime?>(sortieLe),
      'ajouteLe': serializer.toJson<DateTime?>(ajouteLe),
      'position': serializer.toJson<int>(position),
    };
  }

  VodItemRow copyWith({
    int? id,
    int? sourceId,
    VodKind? type,
    String? streamUrl,
    String? titre,
    String? titreNormalise,
    Value<String?> affiche = const Value.absent(),
    Value<String?> categorie = const Value.absent(),
    Value<int?> annee = const Value.absent(),
    Value<int?> dureeS = const Value.absent(),
    Value<double?> note = const Value.absent(),
    Value<String?> extension = const Value.absent(),
    Value<int?> seriesId = const Value.absent(),
    Value<int?> saison = const Value.absent(),
    Value<int?> episode = const Value.absent(),
    Value<String?> genres = const Value.absent(),
    Value<String?> qualite = const Value.absent(),
    Value<DateTime?> sortieLe = const Value.absent(),
    Value<DateTime?> ajouteLe = const Value.absent(),
    int? position,
  }) => VodItemRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    type: type ?? this.type,
    streamUrl: streamUrl ?? this.streamUrl,
    titre: titre ?? this.titre,
    titreNormalise: titreNormalise ?? this.titreNormalise,
    affiche: affiche.present ? affiche.value : this.affiche,
    categorie: categorie.present ? categorie.value : this.categorie,
    annee: annee.present ? annee.value : this.annee,
    dureeS: dureeS.present ? dureeS.value : this.dureeS,
    note: note.present ? note.value : this.note,
    extension: extension.present ? extension.value : this.extension,
    seriesId: seriesId.present ? seriesId.value : this.seriesId,
    saison: saison.present ? saison.value : this.saison,
    episode: episode.present ? episode.value : this.episode,
    genres: genres.present ? genres.value : this.genres,
    qualite: qualite.present ? qualite.value : this.qualite,
    sortieLe: sortieLe.present ? sortieLe.value : this.sortieLe,
    ajouteLe: ajouteLe.present ? ajouteLe.value : this.ajouteLe,
    position: position ?? this.position,
  );
  VodItemRow copyWithCompanion(VodItemsCompanion data) {
    return VodItemRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      type: data.type.present ? data.type.value : this.type,
      streamUrl: data.streamUrl.present ? data.streamUrl.value : this.streamUrl,
      titre: data.titre.present ? data.titre.value : this.titre,
      titreNormalise: data.titreNormalise.present
          ? data.titreNormalise.value
          : this.titreNormalise,
      affiche: data.affiche.present ? data.affiche.value : this.affiche,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      annee: data.annee.present ? data.annee.value : this.annee,
      dureeS: data.dureeS.present ? data.dureeS.value : this.dureeS,
      note: data.note.present ? data.note.value : this.note,
      extension: data.extension.present ? data.extension.value : this.extension,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      saison: data.saison.present ? data.saison.value : this.saison,
      episode: data.episode.present ? data.episode.value : this.episode,
      genres: data.genres.present ? data.genres.value : this.genres,
      qualite: data.qualite.present ? data.qualite.value : this.qualite,
      sortieLe: data.sortieLe.present ? data.sortieLe.value : this.sortieLe,
      ajouteLe: data.ajouteLe.present ? data.ajouteLe.value : this.ajouteLe,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VodItemRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('type: $type, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('titre: $titre, ')
          ..write('titreNormalise: $titreNormalise, ')
          ..write('affiche: $affiche, ')
          ..write('categorie: $categorie, ')
          ..write('annee: $annee, ')
          ..write('dureeS: $dureeS, ')
          ..write('note: $note, ')
          ..write('extension: $extension, ')
          ..write('seriesId: $seriesId, ')
          ..write('saison: $saison, ')
          ..write('episode: $episode, ')
          ..write('genres: $genres, ')
          ..write('qualite: $qualite, ')
          ..write('sortieLe: $sortieLe, ')
          ..write('ajouteLe: $ajouteLe, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    type,
    streamUrl,
    titre,
    titreNormalise,
    affiche,
    categorie,
    annee,
    dureeS,
    note,
    extension,
    seriesId,
    saison,
    episode,
    genres,
    qualite,
    sortieLe,
    ajouteLe,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VodItemRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.type == this.type &&
          other.streamUrl == this.streamUrl &&
          other.titre == this.titre &&
          other.titreNormalise == this.titreNormalise &&
          other.affiche == this.affiche &&
          other.categorie == this.categorie &&
          other.annee == this.annee &&
          other.dureeS == this.dureeS &&
          other.note == this.note &&
          other.extension == this.extension &&
          other.seriesId == this.seriesId &&
          other.saison == this.saison &&
          other.episode == this.episode &&
          other.genres == this.genres &&
          other.qualite == this.qualite &&
          other.sortieLe == this.sortieLe &&
          other.ajouteLe == this.ajouteLe &&
          other.position == this.position);
}

class VodItemsCompanion extends UpdateCompanion<VodItemRow> {
  final Value<int> id;
  final Value<int> sourceId;
  final Value<VodKind> type;
  final Value<String> streamUrl;
  final Value<String> titre;
  final Value<String> titreNormalise;
  final Value<String?> affiche;
  final Value<String?> categorie;
  final Value<int?> annee;
  final Value<int?> dureeS;
  final Value<double?> note;
  final Value<String?> extension;
  final Value<int?> seriesId;
  final Value<int?> saison;
  final Value<int?> episode;
  final Value<String?> genres;
  final Value<String?> qualite;
  final Value<DateTime?> sortieLe;
  final Value<DateTime?> ajouteLe;
  final Value<int> position;
  const VodItemsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.type = const Value.absent(),
    this.streamUrl = const Value.absent(),
    this.titre = const Value.absent(),
    this.titreNormalise = const Value.absent(),
    this.affiche = const Value.absent(),
    this.categorie = const Value.absent(),
    this.annee = const Value.absent(),
    this.dureeS = const Value.absent(),
    this.note = const Value.absent(),
    this.extension = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.saison = const Value.absent(),
    this.episode = const Value.absent(),
    this.genres = const Value.absent(),
    this.qualite = const Value.absent(),
    this.sortieLe = const Value.absent(),
    this.ajouteLe = const Value.absent(),
    this.position = const Value.absent(),
  });
  VodItemsCompanion.insert({
    this.id = const Value.absent(),
    required int sourceId,
    required VodKind type,
    required String streamUrl,
    required String titre,
    required String titreNormalise,
    this.affiche = const Value.absent(),
    this.categorie = const Value.absent(),
    this.annee = const Value.absent(),
    this.dureeS = const Value.absent(),
    this.note = const Value.absent(),
    this.extension = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.saison = const Value.absent(),
    this.episode = const Value.absent(),
    this.genres = const Value.absent(),
    this.qualite = const Value.absent(),
    this.sortieLe = const Value.absent(),
    this.ajouteLe = const Value.absent(),
    required int position,
  }) : sourceId = Value(sourceId),
       type = Value(type),
       streamUrl = Value(streamUrl),
       titre = Value(titre),
       titreNormalise = Value(titreNormalise),
       position = Value(position);
  static Insertable<VodItemRow> custom({
    Expression<int>? id,
    Expression<int>? sourceId,
    Expression<String>? type,
    Expression<String>? streamUrl,
    Expression<String>? titre,
    Expression<String>? titreNormalise,
    Expression<String>? affiche,
    Expression<String>? categorie,
    Expression<int>? annee,
    Expression<int>? dureeS,
    Expression<double>? note,
    Expression<String>? extension,
    Expression<int>? seriesId,
    Expression<int>? saison,
    Expression<int>? episode,
    Expression<String>? genres,
    Expression<String>? qualite,
    Expression<DateTime>? sortieLe,
    Expression<DateTime>? ajouteLe,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (type != null) 'type': type,
      if (streamUrl != null) 'stream_url': streamUrl,
      if (titre != null) 'titre': titre,
      if (titreNormalise != null) 'titre_normalise': titreNormalise,
      if (affiche != null) 'affiche': affiche,
      if (categorie != null) 'categorie': categorie,
      if (annee != null) 'annee': annee,
      if (dureeS != null) 'duree_s': dureeS,
      if (note != null) 'note': note,
      if (extension != null) 'extension': extension,
      if (seriesId != null) 'series_id': seriesId,
      if (saison != null) 'saison': saison,
      if (episode != null) 'episode': episode,
      if (genres != null) 'genres': genres,
      if (qualite != null) 'qualite': qualite,
      if (sortieLe != null) 'sortie_le': sortieLe,
      if (ajouteLe != null) 'ajoute_le': ajouteLe,
      if (position != null) 'position': position,
    });
  }

  VodItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? sourceId,
    Value<VodKind>? type,
    Value<String>? streamUrl,
    Value<String>? titre,
    Value<String>? titreNormalise,
    Value<String?>? affiche,
    Value<String?>? categorie,
    Value<int?>? annee,
    Value<int?>? dureeS,
    Value<double?>? note,
    Value<String?>? extension,
    Value<int?>? seriesId,
    Value<int?>? saison,
    Value<int?>? episode,
    Value<String?>? genres,
    Value<String?>? qualite,
    Value<DateTime?>? sortieLe,
    Value<DateTime?>? ajouteLe,
    Value<int>? position,
  }) {
    return VodItemsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      type: type ?? this.type,
      streamUrl: streamUrl ?? this.streamUrl,
      titre: titre ?? this.titre,
      titreNormalise: titreNormalise ?? this.titreNormalise,
      affiche: affiche ?? this.affiche,
      categorie: categorie ?? this.categorie,
      annee: annee ?? this.annee,
      dureeS: dureeS ?? this.dureeS,
      note: note ?? this.note,
      extension: extension ?? this.extension,
      seriesId: seriesId ?? this.seriesId,
      saison: saison ?? this.saison,
      episode: episode ?? this.episode,
      genres: genres ?? this.genres,
      qualite: qualite ?? this.qualite,
      sortieLe: sortieLe ?? this.sortieLe,
      ajouteLe: ajouteLe ?? this.ajouteLe,
      position: position ?? this.position,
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
    if (type.present) {
      map['type'] = Variable<String>(
        $VodItemsTable.$convertertype.toSql(type.value),
      );
    }
    if (streamUrl.present) {
      map['stream_url'] = Variable<String>(streamUrl.value);
    }
    if (titre.present) {
      map['titre'] = Variable<String>(titre.value);
    }
    if (titreNormalise.present) {
      map['titre_normalise'] = Variable<String>(titreNormalise.value);
    }
    if (affiche.present) {
      map['affiche'] = Variable<String>(affiche.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (annee.present) {
      map['annee'] = Variable<int>(annee.value);
    }
    if (dureeS.present) {
      map['duree_s'] = Variable<int>(dureeS.value);
    }
    if (note.present) {
      map['note'] = Variable<double>(note.value);
    }
    if (extension.present) {
      map['extension'] = Variable<String>(extension.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<int>(seriesId.value);
    }
    if (saison.present) {
      map['saison'] = Variable<int>(saison.value);
    }
    if (episode.present) {
      map['episode'] = Variable<int>(episode.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (qualite.present) {
      map['qualite'] = Variable<String>(qualite.value);
    }
    if (sortieLe.present) {
      map['sortie_le'] = Variable<DateTime>(sortieLe.value);
    }
    if (ajouteLe.present) {
      map['ajoute_le'] = Variable<DateTime>(ajouteLe.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VodItemsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('type: $type, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('titre: $titre, ')
          ..write('titreNormalise: $titreNormalise, ')
          ..write('affiche: $affiche, ')
          ..write('categorie: $categorie, ')
          ..write('annee: $annee, ')
          ..write('dureeS: $dureeS, ')
          ..write('note: $note, ')
          ..write('extension: $extension, ')
          ..write('seriesId: $seriesId, ')
          ..write('saison: $saison, ')
          ..write('episode: $episode, ')
          ..write('genres: $genres, ')
          ..write('qualite: $qualite, ')
          ..write('sortieLe: $sortieLe, ')
          ..write('ajouteLe: $ajouteLe, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $VodDetailsTable extends VodDetails
    with TableInfo<$VodDetailsTable, VodDetailsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VodDetailsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _synopsisMeta = const VerificationMeta(
    'synopsis',
  );
  @override
  late final GeneratedColumn<String> synopsis = GeneratedColumn<String>(
    'synopsis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _castingMeta = const VerificationMeta(
    'casting',
  );
  @override
  late final GeneratedColumn<String> casting = GeneratedColumn<String>(
    'casting',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realisateurMeta = const VerificationMeta(
    'realisateur',
  );
  @override
  late final GeneratedColumn<String> realisateur = GeneratedColumn<String>(
    'realisateur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bandeAnnonceMeta = const VerificationMeta(
    'bandeAnnonce',
  );
  @override
  late final GeneratedColumn<String> bandeAnnonce = GeneratedColumn<String>(
    'bande_annonce',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dureeSMeta = const VerificationMeta('dureeS');
  @override
  late final GeneratedColumn<int> dureeS = GeneratedColumn<int>(
    'duree_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anneeMeta = const VerificationMeta('annee');
  @override
  late final GeneratedColumn<int> annee = GeneratedColumn<int>(
    'annee',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<double> note = GeneratedColumn<double>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fondMeta = const VerificationMeta('fond');
  @override
  late final GeneratedColumn<String> fond = GeneratedColumn<String>(
    'fond',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualiteMeta = const VerificationMeta(
    'qualite',
  );
  @override
  late final GeneratedColumn<String> qualite = GeneratedColumn<String>(
    'qualite',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortieLeMeta = const VerificationMeta(
    'sortieLe',
  );
  @override
  late final GeneratedColumn<DateTime> sortieLe = GeneratedColumn<DateTime>(
    'sortie_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    sourceId,
    streamUrl,
    synopsis,
    casting,
    realisateur,
    genre,
    bandeAnnonce,
    dureeS,
    annee,
    note,
    fond,
    qualite,
    sortieLe,
    majLe,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vod_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<VodDetailsRow> instance, {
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
    if (data.containsKey('synopsis')) {
      context.handle(
        _synopsisMeta,
        synopsis.isAcceptableOrUnknown(data['synopsis']!, _synopsisMeta),
      );
    }
    if (data.containsKey('casting')) {
      context.handle(
        _castingMeta,
        casting.isAcceptableOrUnknown(data['casting']!, _castingMeta),
      );
    }
    if (data.containsKey('realisateur')) {
      context.handle(
        _realisateurMeta,
        realisateur.isAcceptableOrUnknown(
          data['realisateur']!,
          _realisateurMeta,
        ),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('bande_annonce')) {
      context.handle(
        _bandeAnnonceMeta,
        bandeAnnonce.isAcceptableOrUnknown(
          data['bande_annonce']!,
          _bandeAnnonceMeta,
        ),
      );
    }
    if (data.containsKey('duree_s')) {
      context.handle(
        _dureeSMeta,
        dureeS.isAcceptableOrUnknown(data['duree_s']!, _dureeSMeta),
      );
    }
    if (data.containsKey('annee')) {
      context.handle(
        _anneeMeta,
        annee.isAcceptableOrUnknown(data['annee']!, _anneeMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('fond')) {
      context.handle(
        _fondMeta,
        fond.isAcceptableOrUnknown(data['fond']!, _fondMeta),
      );
    }
    if (data.containsKey('qualite')) {
      context.handle(
        _qualiteMeta,
        qualite.isAcceptableOrUnknown(data['qualite']!, _qualiteMeta),
      );
    }
    if (data.containsKey('sortie_le')) {
      context.handle(
        _sortieLeMeta,
        sortieLe.isAcceptableOrUnknown(data['sortie_le']!, _sortieLeMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {sourceId, streamUrl};
  @override
  VodDetailsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VodDetailsRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      streamUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_url'],
      )!,
      synopsis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synopsis'],
      ),
      casting: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}casting'],
      ),
      realisateur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}realisateur'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      bandeAnnonce: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bande_annonce'],
      ),
      dureeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duree_s'],
      ),
      annee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annee'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}note'],
      ),
      fond: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fond'],
      ),
      qualite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qualite'],
      ),
      sortieLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sortie_le'],
      ),
      majLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}maj_le'],
      )!,
    );
  }

  @override
  $VodDetailsTable createAlias(String alias) {
    return $VodDetailsTable(attachedDatabase, alias);
  }
}

class VodDetailsRow extends DataClass implements Insertable<VodDetailsRow> {
  final int sourceId;
  final String streamUrl;
  final String? synopsis;
  final String? casting;
  final String? realisateur;
  final String? genre;
  final String? bandeAnnonce;
  final int? dureeS;
  final int? annee;
  final double? note;
  final String? fond;
  final String? qualite;
  final DateTime? sortieLe;
  final DateTime majLe;
  const VodDetailsRow({
    required this.sourceId,
    required this.streamUrl,
    this.synopsis,
    this.casting,
    this.realisateur,
    this.genre,
    this.bandeAnnonce,
    this.dureeS,
    this.annee,
    this.note,
    this.fond,
    this.qualite,
    this.sortieLe,
    required this.majLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<int>(sourceId);
    map['stream_url'] = Variable<String>(streamUrl);
    if (!nullToAbsent || synopsis != null) {
      map['synopsis'] = Variable<String>(synopsis);
    }
    if (!nullToAbsent || casting != null) {
      map['casting'] = Variable<String>(casting);
    }
    if (!nullToAbsent || realisateur != null) {
      map['realisateur'] = Variable<String>(realisateur);
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || bandeAnnonce != null) {
      map['bande_annonce'] = Variable<String>(bandeAnnonce);
    }
    if (!nullToAbsent || dureeS != null) {
      map['duree_s'] = Variable<int>(dureeS);
    }
    if (!nullToAbsent || annee != null) {
      map['annee'] = Variable<int>(annee);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<double>(note);
    }
    if (!nullToAbsent || fond != null) {
      map['fond'] = Variable<String>(fond);
    }
    if (!nullToAbsent || qualite != null) {
      map['qualite'] = Variable<String>(qualite);
    }
    if (!nullToAbsent || sortieLe != null) {
      map['sortie_le'] = Variable<DateTime>(sortieLe);
    }
    map['maj_le'] = Variable<DateTime>(majLe);
    return map;
  }

  VodDetailsCompanion toCompanion(bool nullToAbsent) {
    return VodDetailsCompanion(
      sourceId: Value(sourceId),
      streamUrl: Value(streamUrl),
      synopsis: synopsis == null && nullToAbsent
          ? const Value.absent()
          : Value(synopsis),
      casting: casting == null && nullToAbsent
          ? const Value.absent()
          : Value(casting),
      realisateur: realisateur == null && nullToAbsent
          ? const Value.absent()
          : Value(realisateur),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      bandeAnnonce: bandeAnnonce == null && nullToAbsent
          ? const Value.absent()
          : Value(bandeAnnonce),
      dureeS: dureeS == null && nullToAbsent
          ? const Value.absent()
          : Value(dureeS),
      annee: annee == null && nullToAbsent
          ? const Value.absent()
          : Value(annee),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      fond: fond == null && nullToAbsent ? const Value.absent() : Value(fond),
      qualite: qualite == null && nullToAbsent
          ? const Value.absent()
          : Value(qualite),
      sortieLe: sortieLe == null && nullToAbsent
          ? const Value.absent()
          : Value(sortieLe),
      majLe: Value(majLe),
    );
  }

  factory VodDetailsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VodDetailsRow(
      sourceId: serializer.fromJson<int>(json['sourceId']),
      streamUrl: serializer.fromJson<String>(json['streamUrl']),
      synopsis: serializer.fromJson<String?>(json['synopsis']),
      casting: serializer.fromJson<String?>(json['casting']),
      realisateur: serializer.fromJson<String?>(json['realisateur']),
      genre: serializer.fromJson<String?>(json['genre']),
      bandeAnnonce: serializer.fromJson<String?>(json['bandeAnnonce']),
      dureeS: serializer.fromJson<int?>(json['dureeS']),
      annee: serializer.fromJson<int?>(json['annee']),
      note: serializer.fromJson<double?>(json['note']),
      fond: serializer.fromJson<String?>(json['fond']),
      qualite: serializer.fromJson<String?>(json['qualite']),
      sortieLe: serializer.fromJson<DateTime?>(json['sortieLe']),
      majLe: serializer.fromJson<DateTime>(json['majLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<int>(sourceId),
      'streamUrl': serializer.toJson<String>(streamUrl),
      'synopsis': serializer.toJson<String?>(synopsis),
      'casting': serializer.toJson<String?>(casting),
      'realisateur': serializer.toJson<String?>(realisateur),
      'genre': serializer.toJson<String?>(genre),
      'bandeAnnonce': serializer.toJson<String?>(bandeAnnonce),
      'dureeS': serializer.toJson<int?>(dureeS),
      'annee': serializer.toJson<int?>(annee),
      'note': serializer.toJson<double?>(note),
      'fond': serializer.toJson<String?>(fond),
      'qualite': serializer.toJson<String?>(qualite),
      'sortieLe': serializer.toJson<DateTime?>(sortieLe),
      'majLe': serializer.toJson<DateTime>(majLe),
    };
  }

  VodDetailsRow copyWith({
    int? sourceId,
    String? streamUrl,
    Value<String?> synopsis = const Value.absent(),
    Value<String?> casting = const Value.absent(),
    Value<String?> realisateur = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    Value<String?> bandeAnnonce = const Value.absent(),
    Value<int?> dureeS = const Value.absent(),
    Value<int?> annee = const Value.absent(),
    Value<double?> note = const Value.absent(),
    Value<String?> fond = const Value.absent(),
    Value<String?> qualite = const Value.absent(),
    Value<DateTime?> sortieLe = const Value.absent(),
    DateTime? majLe,
  }) => VodDetailsRow(
    sourceId: sourceId ?? this.sourceId,
    streamUrl: streamUrl ?? this.streamUrl,
    synopsis: synopsis.present ? synopsis.value : this.synopsis,
    casting: casting.present ? casting.value : this.casting,
    realisateur: realisateur.present ? realisateur.value : this.realisateur,
    genre: genre.present ? genre.value : this.genre,
    bandeAnnonce: bandeAnnonce.present ? bandeAnnonce.value : this.bandeAnnonce,
    dureeS: dureeS.present ? dureeS.value : this.dureeS,
    annee: annee.present ? annee.value : this.annee,
    note: note.present ? note.value : this.note,
    fond: fond.present ? fond.value : this.fond,
    qualite: qualite.present ? qualite.value : this.qualite,
    sortieLe: sortieLe.present ? sortieLe.value : this.sortieLe,
    majLe: majLe ?? this.majLe,
  );
  VodDetailsRow copyWithCompanion(VodDetailsCompanion data) {
    return VodDetailsRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      streamUrl: data.streamUrl.present ? data.streamUrl.value : this.streamUrl,
      synopsis: data.synopsis.present ? data.synopsis.value : this.synopsis,
      casting: data.casting.present ? data.casting.value : this.casting,
      realisateur: data.realisateur.present
          ? data.realisateur.value
          : this.realisateur,
      genre: data.genre.present ? data.genre.value : this.genre,
      bandeAnnonce: data.bandeAnnonce.present
          ? data.bandeAnnonce.value
          : this.bandeAnnonce,
      dureeS: data.dureeS.present ? data.dureeS.value : this.dureeS,
      annee: data.annee.present ? data.annee.value : this.annee,
      note: data.note.present ? data.note.value : this.note,
      fond: data.fond.present ? data.fond.value : this.fond,
      qualite: data.qualite.present ? data.qualite.value : this.qualite,
      sortieLe: data.sortieLe.present ? data.sortieLe.value : this.sortieLe,
      majLe: data.majLe.present ? data.majLe.value : this.majLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VodDetailsRow(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('synopsis: $synopsis, ')
          ..write('casting: $casting, ')
          ..write('realisateur: $realisateur, ')
          ..write('genre: $genre, ')
          ..write('bandeAnnonce: $bandeAnnonce, ')
          ..write('dureeS: $dureeS, ')
          ..write('annee: $annee, ')
          ..write('note: $note, ')
          ..write('fond: $fond, ')
          ..write('qualite: $qualite, ')
          ..write('sortieLe: $sortieLe, ')
          ..write('majLe: $majLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    streamUrl,
    synopsis,
    casting,
    realisateur,
    genre,
    bandeAnnonce,
    dureeS,
    annee,
    note,
    fond,
    qualite,
    sortieLe,
    majLe,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VodDetailsRow &&
          other.sourceId == this.sourceId &&
          other.streamUrl == this.streamUrl &&
          other.synopsis == this.synopsis &&
          other.casting == this.casting &&
          other.realisateur == this.realisateur &&
          other.genre == this.genre &&
          other.bandeAnnonce == this.bandeAnnonce &&
          other.dureeS == this.dureeS &&
          other.annee == this.annee &&
          other.note == this.note &&
          other.fond == this.fond &&
          other.qualite == this.qualite &&
          other.sortieLe == this.sortieLe &&
          other.majLe == this.majLe);
}

class VodDetailsCompanion extends UpdateCompanion<VodDetailsRow> {
  final Value<int> sourceId;
  final Value<String> streamUrl;
  final Value<String?> synopsis;
  final Value<String?> casting;
  final Value<String?> realisateur;
  final Value<String?> genre;
  final Value<String?> bandeAnnonce;
  final Value<int?> dureeS;
  final Value<int?> annee;
  final Value<double?> note;
  final Value<String?> fond;
  final Value<String?> qualite;
  final Value<DateTime?> sortieLe;
  final Value<DateTime> majLe;
  final Value<int> rowid;
  const VodDetailsCompanion({
    this.sourceId = const Value.absent(),
    this.streamUrl = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.casting = const Value.absent(),
    this.realisateur = const Value.absent(),
    this.genre = const Value.absent(),
    this.bandeAnnonce = const Value.absent(),
    this.dureeS = const Value.absent(),
    this.annee = const Value.absent(),
    this.note = const Value.absent(),
    this.fond = const Value.absent(),
    this.qualite = const Value.absent(),
    this.sortieLe = const Value.absent(),
    this.majLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VodDetailsCompanion.insert({
    required int sourceId,
    required String streamUrl,
    this.synopsis = const Value.absent(),
    this.casting = const Value.absent(),
    this.realisateur = const Value.absent(),
    this.genre = const Value.absent(),
    this.bandeAnnonce = const Value.absent(),
    this.dureeS = const Value.absent(),
    this.annee = const Value.absent(),
    this.note = const Value.absent(),
    this.fond = const Value.absent(),
    this.qualite = const Value.absent(),
    this.sortieLe = const Value.absent(),
    required DateTime majLe,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       streamUrl = Value(streamUrl),
       majLe = Value(majLe);
  static Insertable<VodDetailsRow> custom({
    Expression<int>? sourceId,
    Expression<String>? streamUrl,
    Expression<String>? synopsis,
    Expression<String>? casting,
    Expression<String>? realisateur,
    Expression<String>? genre,
    Expression<String>? bandeAnnonce,
    Expression<int>? dureeS,
    Expression<int>? annee,
    Expression<double>? note,
    Expression<String>? fond,
    Expression<String>? qualite,
    Expression<DateTime>? sortieLe,
    Expression<DateTime>? majLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (streamUrl != null) 'stream_url': streamUrl,
      if (synopsis != null) 'synopsis': synopsis,
      if (casting != null) 'casting': casting,
      if (realisateur != null) 'realisateur': realisateur,
      if (genre != null) 'genre': genre,
      if (bandeAnnonce != null) 'bande_annonce': bandeAnnonce,
      if (dureeS != null) 'duree_s': dureeS,
      if (annee != null) 'annee': annee,
      if (note != null) 'note': note,
      if (fond != null) 'fond': fond,
      if (qualite != null) 'qualite': qualite,
      if (sortieLe != null) 'sortie_le': sortieLe,
      if (majLe != null) 'maj_le': majLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VodDetailsCompanion copyWith({
    Value<int>? sourceId,
    Value<String>? streamUrl,
    Value<String?>? synopsis,
    Value<String?>? casting,
    Value<String?>? realisateur,
    Value<String?>? genre,
    Value<String?>? bandeAnnonce,
    Value<int?>? dureeS,
    Value<int?>? annee,
    Value<double?>? note,
    Value<String?>? fond,
    Value<String?>? qualite,
    Value<DateTime?>? sortieLe,
    Value<DateTime>? majLe,
    Value<int>? rowid,
  }) {
    return VodDetailsCompanion(
      sourceId: sourceId ?? this.sourceId,
      streamUrl: streamUrl ?? this.streamUrl,
      synopsis: synopsis ?? this.synopsis,
      casting: casting ?? this.casting,
      realisateur: realisateur ?? this.realisateur,
      genre: genre ?? this.genre,
      bandeAnnonce: bandeAnnonce ?? this.bandeAnnonce,
      dureeS: dureeS ?? this.dureeS,
      annee: annee ?? this.annee,
      note: note ?? this.note,
      fond: fond ?? this.fond,
      qualite: qualite ?? this.qualite,
      sortieLe: sortieLe ?? this.sortieLe,
      majLe: majLe ?? this.majLe,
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
    if (synopsis.present) {
      map['synopsis'] = Variable<String>(synopsis.value);
    }
    if (casting.present) {
      map['casting'] = Variable<String>(casting.value);
    }
    if (realisateur.present) {
      map['realisateur'] = Variable<String>(realisateur.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (bandeAnnonce.present) {
      map['bande_annonce'] = Variable<String>(bandeAnnonce.value);
    }
    if (dureeS.present) {
      map['duree_s'] = Variable<int>(dureeS.value);
    }
    if (annee.present) {
      map['annee'] = Variable<int>(annee.value);
    }
    if (note.present) {
      map['note'] = Variable<double>(note.value);
    }
    if (fond.present) {
      map['fond'] = Variable<String>(fond.value);
    }
    if (qualite.present) {
      map['qualite'] = Variable<String>(qualite.value);
    }
    if (sortieLe.present) {
      map['sortie_le'] = Variable<DateTime>(sortieLe.value);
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
    return (StringBuffer('VodDetailsCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('synopsis: $synopsis, ')
          ..write('casting: $casting, ')
          ..write('realisateur: $realisateur, ')
          ..write('genre: $genre, ')
          ..write('bandeAnnonce: $bandeAnnonce, ')
          ..write('dureeS: $dureeS, ')
          ..write('annee: $annee, ')
          ..write('note: $note, ')
          ..write('fond: $fond, ')
          ..write('qualite: $qualite, ')
          ..write('sortieLe: $sortieLe, ')
          ..write('majLe: $majLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeriesTable extends Series with TableInfo<$SeriesTable, SeriesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _idFournisseurMeta = const VerificationMeta(
    'idFournisseur',
  );
  @override
  late final GeneratedColumn<String> idFournisseur = GeneratedColumn<String>(
    'id_fournisseur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idXtreamMeta = const VerificationMeta(
    'idXtream',
  );
  @override
  late final GeneratedColumn<String> idXtream = GeneratedColumn<String>(
    'id_xtream',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titreMeta = const VerificationMeta('titre');
  @override
  late final GeneratedColumn<String> titre = GeneratedColumn<String>(
    'titre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titreNormaliseMeta = const VerificationMeta(
    'titreNormalise',
  );
  @override
  late final GeneratedColumn<String> titreNormalise = GeneratedColumn<String>(
    'titre_normalise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _afficheMeta = const VerificationMeta(
    'affiche',
  );
  @override
  late final GeneratedColumn<String> affiche = GeneratedColumn<String>(
    'affiche',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fondMeta = const VerificationMeta('fond');
  @override
  late final GeneratedColumn<String> fond = GeneratedColumn<String>(
    'fond',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categorieMeta = const VerificationMeta(
    'categorie',
  );
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
    'categorie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _synopsisMeta = const VerificationMeta(
    'synopsis',
  );
  @override
  late final GeneratedColumn<String> synopsis = GeneratedColumn<String>(
    'synopsis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _castingMeta = const VerificationMeta(
    'casting',
  );
  @override
  late final GeneratedColumn<String> casting = GeneratedColumn<String>(
    'casting',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anneeMeta = const VerificationMeta('annee');
  @override
  late final GeneratedColumn<int> annee = GeneratedColumn<int>(
    'annee',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<double> note = GeneratedColumn<double>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ajouteLeMeta = const VerificationMeta(
    'ajouteLe',
  );
  @override
  late final GeneratedColumn<DateTime> ajouteLe = GeneratedColumn<DateTime>(
    'ajoute_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _detailsMajLeMeta = const VerificationMeta(
    'detailsMajLe',
  );
  @override
  late final GeneratedColumn<DateTime> detailsMajLe = GeneratedColumn<DateTime>(
    'details_maj_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    idFournisseur,
    idXtream,
    titre,
    titreNormalise,
    affiche,
    fond,
    categorie,
    synopsis,
    casting,
    annee,
    note,
    genres,
    ajouteLe,
    position,
    detailsMajLe,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'series';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeriesRow> instance, {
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
    if (data.containsKey('id_fournisseur')) {
      context.handle(
        _idFournisseurMeta,
        idFournisseur.isAcceptableOrUnknown(
          data['id_fournisseur']!,
          _idFournisseurMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idFournisseurMeta);
    }
    if (data.containsKey('id_xtream')) {
      context.handle(
        _idXtreamMeta,
        idXtream.isAcceptableOrUnknown(data['id_xtream']!, _idXtreamMeta),
      );
    }
    if (data.containsKey('titre')) {
      context.handle(
        _titreMeta,
        titre.isAcceptableOrUnknown(data['titre']!, _titreMeta),
      );
    } else if (isInserting) {
      context.missing(_titreMeta);
    }
    if (data.containsKey('titre_normalise')) {
      context.handle(
        _titreNormaliseMeta,
        titreNormalise.isAcceptableOrUnknown(
          data['titre_normalise']!,
          _titreNormaliseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titreNormaliseMeta);
    }
    if (data.containsKey('affiche')) {
      context.handle(
        _afficheMeta,
        affiche.isAcceptableOrUnknown(data['affiche']!, _afficheMeta),
      );
    }
    if (data.containsKey('fond')) {
      context.handle(
        _fondMeta,
        fond.isAcceptableOrUnknown(data['fond']!, _fondMeta),
      );
    }
    if (data.containsKey('categorie')) {
      context.handle(
        _categorieMeta,
        categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta),
      );
    }
    if (data.containsKey('synopsis')) {
      context.handle(
        _synopsisMeta,
        synopsis.isAcceptableOrUnknown(data['synopsis']!, _synopsisMeta),
      );
    }
    if (data.containsKey('casting')) {
      context.handle(
        _castingMeta,
        casting.isAcceptableOrUnknown(data['casting']!, _castingMeta),
      );
    }
    if (data.containsKey('annee')) {
      context.handle(
        _anneeMeta,
        annee.isAcceptableOrUnknown(data['annee']!, _anneeMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('genres')) {
      context.handle(
        _genresMeta,
        genres.isAcceptableOrUnknown(data['genres']!, _genresMeta),
      );
    }
    if (data.containsKey('ajoute_le')) {
      context.handle(
        _ajouteLeMeta,
        ajouteLe.isAcceptableOrUnknown(data['ajoute_le']!, _ajouteLeMeta),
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
    if (data.containsKey('details_maj_le')) {
      context.handle(
        _detailsMajLeMeta,
        detailsMajLe.isAcceptableOrUnknown(
          data['details_maj_le']!,
          _detailsMajLeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, idFournisseur},
  ];
  @override
  SeriesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeriesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      idFournisseur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_fournisseur'],
      )!,
      idXtream: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_xtream'],
      ),
      titre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre'],
      )!,
      titreNormalise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre_normalise'],
      )!,
      affiche: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}affiche'],
      ),
      fond: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fond'],
      ),
      categorie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categorie'],
      ),
      synopsis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synopsis'],
      ),
      casting: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}casting'],
      ),
      annee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annee'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}note'],
      ),
      genres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres'],
      ),
      ajouteLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ajoute_le'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      detailsMajLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}details_maj_le'],
      ),
    );
  }

  @override
  $SeriesTable createAlias(String alias) {
    return $SeriesTable(attachedDatabase, alias);
  }
}

class SeriesRow extends DataClass implements Insertable<SeriesRow> {
  final int id;
  final int sourceId;
  final String idFournisseur;

  /// `series_id` Xtream : celui de la source Xtream, ou celui trouvé dans
  /// `get_series` pour une playlist M3U générée par un serveur Xtream
  /// (rapprochement par nom). `null` : pas de `get_series_info`.
  final String? idXtream;
  final String titre;
  final String titreNormalise;
  final String? affiche;
  final String? fond;
  final String? categorie;
  final String? synopsis;
  final String? casting;
  final int? annee;

  /// Note sur 10.
  final double? note;

  /// Genre tel que le fournisseur l'écrit (« Drame, Aventure »).
  final String? genres;
  final DateTime? ajouteLe;
  final int position;

  /// Dernier chargement de `get_series_info` (RG10), en UTC ; `null` :
  /// jamais chargé.
  final DateTime? detailsMajLe;
  const SeriesRow({
    required this.id,
    required this.sourceId,
    required this.idFournisseur,
    this.idXtream,
    required this.titre,
    required this.titreNormalise,
    this.affiche,
    this.fond,
    this.categorie,
    this.synopsis,
    this.casting,
    this.annee,
    this.note,
    this.genres,
    this.ajouteLe,
    required this.position,
    this.detailsMajLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<int>(sourceId);
    map['id_fournisseur'] = Variable<String>(idFournisseur);
    if (!nullToAbsent || idXtream != null) {
      map['id_xtream'] = Variable<String>(idXtream);
    }
    map['titre'] = Variable<String>(titre);
    map['titre_normalise'] = Variable<String>(titreNormalise);
    if (!nullToAbsent || affiche != null) {
      map['affiche'] = Variable<String>(affiche);
    }
    if (!nullToAbsent || fond != null) {
      map['fond'] = Variable<String>(fond);
    }
    if (!nullToAbsent || categorie != null) {
      map['categorie'] = Variable<String>(categorie);
    }
    if (!nullToAbsent || synopsis != null) {
      map['synopsis'] = Variable<String>(synopsis);
    }
    if (!nullToAbsent || casting != null) {
      map['casting'] = Variable<String>(casting);
    }
    if (!nullToAbsent || annee != null) {
      map['annee'] = Variable<int>(annee);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<double>(note);
    }
    if (!nullToAbsent || genres != null) {
      map['genres'] = Variable<String>(genres);
    }
    if (!nullToAbsent || ajouteLe != null) {
      map['ajoute_le'] = Variable<DateTime>(ajouteLe);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || detailsMajLe != null) {
      map['details_maj_le'] = Variable<DateTime>(detailsMajLe);
    }
    return map;
  }

  SeriesCompanion toCompanion(bool nullToAbsent) {
    return SeriesCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      idFournisseur: Value(idFournisseur),
      idXtream: idXtream == null && nullToAbsent
          ? const Value.absent()
          : Value(idXtream),
      titre: Value(titre),
      titreNormalise: Value(titreNormalise),
      affiche: affiche == null && nullToAbsent
          ? const Value.absent()
          : Value(affiche),
      fond: fond == null && nullToAbsent ? const Value.absent() : Value(fond),
      categorie: categorie == null && nullToAbsent
          ? const Value.absent()
          : Value(categorie),
      synopsis: synopsis == null && nullToAbsent
          ? const Value.absent()
          : Value(synopsis),
      casting: casting == null && nullToAbsent
          ? const Value.absent()
          : Value(casting),
      annee: annee == null && nullToAbsent
          ? const Value.absent()
          : Value(annee),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      genres: genres == null && nullToAbsent
          ? const Value.absent()
          : Value(genres),
      ajouteLe: ajouteLe == null && nullToAbsent
          ? const Value.absent()
          : Value(ajouteLe),
      position: Value(position),
      detailsMajLe: detailsMajLe == null && nullToAbsent
          ? const Value.absent()
          : Value(detailsMajLe),
    );
  }

  factory SeriesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeriesRow(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<int>(json['sourceId']),
      idFournisseur: serializer.fromJson<String>(json['idFournisseur']),
      idXtream: serializer.fromJson<String?>(json['idXtream']),
      titre: serializer.fromJson<String>(json['titre']),
      titreNormalise: serializer.fromJson<String>(json['titreNormalise']),
      affiche: serializer.fromJson<String?>(json['affiche']),
      fond: serializer.fromJson<String?>(json['fond']),
      categorie: serializer.fromJson<String?>(json['categorie']),
      synopsis: serializer.fromJson<String?>(json['synopsis']),
      casting: serializer.fromJson<String?>(json['casting']),
      annee: serializer.fromJson<int?>(json['annee']),
      note: serializer.fromJson<double?>(json['note']),
      genres: serializer.fromJson<String?>(json['genres']),
      ajouteLe: serializer.fromJson<DateTime?>(json['ajouteLe']),
      position: serializer.fromJson<int>(json['position']),
      detailsMajLe: serializer.fromJson<DateTime?>(json['detailsMajLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<int>(sourceId),
      'idFournisseur': serializer.toJson<String>(idFournisseur),
      'idXtream': serializer.toJson<String?>(idXtream),
      'titre': serializer.toJson<String>(titre),
      'titreNormalise': serializer.toJson<String>(titreNormalise),
      'affiche': serializer.toJson<String?>(affiche),
      'fond': serializer.toJson<String?>(fond),
      'categorie': serializer.toJson<String?>(categorie),
      'synopsis': serializer.toJson<String?>(synopsis),
      'casting': serializer.toJson<String?>(casting),
      'annee': serializer.toJson<int?>(annee),
      'note': serializer.toJson<double?>(note),
      'genres': serializer.toJson<String?>(genres),
      'ajouteLe': serializer.toJson<DateTime?>(ajouteLe),
      'position': serializer.toJson<int>(position),
      'detailsMajLe': serializer.toJson<DateTime?>(detailsMajLe),
    };
  }

  SeriesRow copyWith({
    int? id,
    int? sourceId,
    String? idFournisseur,
    Value<String?> idXtream = const Value.absent(),
    String? titre,
    String? titreNormalise,
    Value<String?> affiche = const Value.absent(),
    Value<String?> fond = const Value.absent(),
    Value<String?> categorie = const Value.absent(),
    Value<String?> synopsis = const Value.absent(),
    Value<String?> casting = const Value.absent(),
    Value<int?> annee = const Value.absent(),
    Value<double?> note = const Value.absent(),
    Value<String?> genres = const Value.absent(),
    Value<DateTime?> ajouteLe = const Value.absent(),
    int? position,
    Value<DateTime?> detailsMajLe = const Value.absent(),
  }) => SeriesRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    idFournisseur: idFournisseur ?? this.idFournisseur,
    idXtream: idXtream.present ? idXtream.value : this.idXtream,
    titre: titre ?? this.titre,
    titreNormalise: titreNormalise ?? this.titreNormalise,
    affiche: affiche.present ? affiche.value : this.affiche,
    fond: fond.present ? fond.value : this.fond,
    categorie: categorie.present ? categorie.value : this.categorie,
    synopsis: synopsis.present ? synopsis.value : this.synopsis,
    casting: casting.present ? casting.value : this.casting,
    annee: annee.present ? annee.value : this.annee,
    note: note.present ? note.value : this.note,
    genres: genres.present ? genres.value : this.genres,
    ajouteLe: ajouteLe.present ? ajouteLe.value : this.ajouteLe,
    position: position ?? this.position,
    detailsMajLe: detailsMajLe.present ? detailsMajLe.value : this.detailsMajLe,
  );
  SeriesRow copyWithCompanion(SeriesCompanion data) {
    return SeriesRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      idFournisseur: data.idFournisseur.present
          ? data.idFournisseur.value
          : this.idFournisseur,
      idXtream: data.idXtream.present ? data.idXtream.value : this.idXtream,
      titre: data.titre.present ? data.titre.value : this.titre,
      titreNormalise: data.titreNormalise.present
          ? data.titreNormalise.value
          : this.titreNormalise,
      affiche: data.affiche.present ? data.affiche.value : this.affiche,
      fond: data.fond.present ? data.fond.value : this.fond,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      synopsis: data.synopsis.present ? data.synopsis.value : this.synopsis,
      casting: data.casting.present ? data.casting.value : this.casting,
      annee: data.annee.present ? data.annee.value : this.annee,
      note: data.note.present ? data.note.value : this.note,
      genres: data.genres.present ? data.genres.value : this.genres,
      ajouteLe: data.ajouteLe.present ? data.ajouteLe.value : this.ajouteLe,
      position: data.position.present ? data.position.value : this.position,
      detailsMajLe: data.detailsMajLe.present
          ? data.detailsMajLe.value
          : this.detailsMajLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeriesRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('idFournisseur: $idFournisseur, ')
          ..write('idXtream: $idXtream, ')
          ..write('titre: $titre, ')
          ..write('titreNormalise: $titreNormalise, ')
          ..write('affiche: $affiche, ')
          ..write('fond: $fond, ')
          ..write('categorie: $categorie, ')
          ..write('synopsis: $synopsis, ')
          ..write('casting: $casting, ')
          ..write('annee: $annee, ')
          ..write('note: $note, ')
          ..write('genres: $genres, ')
          ..write('ajouteLe: $ajouteLe, ')
          ..write('position: $position, ')
          ..write('detailsMajLe: $detailsMajLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    idFournisseur,
    idXtream,
    titre,
    titreNormalise,
    affiche,
    fond,
    categorie,
    synopsis,
    casting,
    annee,
    note,
    genres,
    ajouteLe,
    position,
    detailsMajLe,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeriesRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.idFournisseur == this.idFournisseur &&
          other.idXtream == this.idXtream &&
          other.titre == this.titre &&
          other.titreNormalise == this.titreNormalise &&
          other.affiche == this.affiche &&
          other.fond == this.fond &&
          other.categorie == this.categorie &&
          other.synopsis == this.synopsis &&
          other.casting == this.casting &&
          other.annee == this.annee &&
          other.note == this.note &&
          other.genres == this.genres &&
          other.ajouteLe == this.ajouteLe &&
          other.position == this.position &&
          other.detailsMajLe == this.detailsMajLe);
}

class SeriesCompanion extends UpdateCompanion<SeriesRow> {
  final Value<int> id;
  final Value<int> sourceId;
  final Value<String> idFournisseur;
  final Value<String?> idXtream;
  final Value<String> titre;
  final Value<String> titreNormalise;
  final Value<String?> affiche;
  final Value<String?> fond;
  final Value<String?> categorie;
  final Value<String?> synopsis;
  final Value<String?> casting;
  final Value<int?> annee;
  final Value<double?> note;
  final Value<String?> genres;
  final Value<DateTime?> ajouteLe;
  final Value<int> position;
  final Value<DateTime?> detailsMajLe;
  const SeriesCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.idFournisseur = const Value.absent(),
    this.idXtream = const Value.absent(),
    this.titre = const Value.absent(),
    this.titreNormalise = const Value.absent(),
    this.affiche = const Value.absent(),
    this.fond = const Value.absent(),
    this.categorie = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.casting = const Value.absent(),
    this.annee = const Value.absent(),
    this.note = const Value.absent(),
    this.genres = const Value.absent(),
    this.ajouteLe = const Value.absent(),
    this.position = const Value.absent(),
    this.detailsMajLe = const Value.absent(),
  });
  SeriesCompanion.insert({
    this.id = const Value.absent(),
    required int sourceId,
    required String idFournisseur,
    this.idXtream = const Value.absent(),
    required String titre,
    required String titreNormalise,
    this.affiche = const Value.absent(),
    this.fond = const Value.absent(),
    this.categorie = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.casting = const Value.absent(),
    this.annee = const Value.absent(),
    this.note = const Value.absent(),
    this.genres = const Value.absent(),
    this.ajouteLe = const Value.absent(),
    required int position,
    this.detailsMajLe = const Value.absent(),
  }) : sourceId = Value(sourceId),
       idFournisseur = Value(idFournisseur),
       titre = Value(titre),
       titreNormalise = Value(titreNormalise),
       position = Value(position);
  static Insertable<SeriesRow> custom({
    Expression<int>? id,
    Expression<int>? sourceId,
    Expression<String>? idFournisseur,
    Expression<String>? idXtream,
    Expression<String>? titre,
    Expression<String>? titreNormalise,
    Expression<String>? affiche,
    Expression<String>? fond,
    Expression<String>? categorie,
    Expression<String>? synopsis,
    Expression<String>? casting,
    Expression<int>? annee,
    Expression<double>? note,
    Expression<String>? genres,
    Expression<DateTime>? ajouteLe,
    Expression<int>? position,
    Expression<DateTime>? detailsMajLe,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (idFournisseur != null) 'id_fournisseur': idFournisseur,
      if (idXtream != null) 'id_xtream': idXtream,
      if (titre != null) 'titre': titre,
      if (titreNormalise != null) 'titre_normalise': titreNormalise,
      if (affiche != null) 'affiche': affiche,
      if (fond != null) 'fond': fond,
      if (categorie != null) 'categorie': categorie,
      if (synopsis != null) 'synopsis': synopsis,
      if (casting != null) 'casting': casting,
      if (annee != null) 'annee': annee,
      if (note != null) 'note': note,
      if (genres != null) 'genres': genres,
      if (ajouteLe != null) 'ajoute_le': ajouteLe,
      if (position != null) 'position': position,
      if (detailsMajLe != null) 'details_maj_le': detailsMajLe,
    });
  }

  SeriesCompanion copyWith({
    Value<int>? id,
    Value<int>? sourceId,
    Value<String>? idFournisseur,
    Value<String?>? idXtream,
    Value<String>? titre,
    Value<String>? titreNormalise,
    Value<String?>? affiche,
    Value<String?>? fond,
    Value<String?>? categorie,
    Value<String?>? synopsis,
    Value<String?>? casting,
    Value<int?>? annee,
    Value<double?>? note,
    Value<String?>? genres,
    Value<DateTime?>? ajouteLe,
    Value<int>? position,
    Value<DateTime?>? detailsMajLe,
  }) {
    return SeriesCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      idFournisseur: idFournisseur ?? this.idFournisseur,
      idXtream: idXtream ?? this.idXtream,
      titre: titre ?? this.titre,
      titreNormalise: titreNormalise ?? this.titreNormalise,
      affiche: affiche ?? this.affiche,
      fond: fond ?? this.fond,
      categorie: categorie ?? this.categorie,
      synopsis: synopsis ?? this.synopsis,
      casting: casting ?? this.casting,
      annee: annee ?? this.annee,
      note: note ?? this.note,
      genres: genres ?? this.genres,
      ajouteLe: ajouteLe ?? this.ajouteLe,
      position: position ?? this.position,
      detailsMajLe: detailsMajLe ?? this.detailsMajLe,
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
    if (idFournisseur.present) {
      map['id_fournisseur'] = Variable<String>(idFournisseur.value);
    }
    if (idXtream.present) {
      map['id_xtream'] = Variable<String>(idXtream.value);
    }
    if (titre.present) {
      map['titre'] = Variable<String>(titre.value);
    }
    if (titreNormalise.present) {
      map['titre_normalise'] = Variable<String>(titreNormalise.value);
    }
    if (affiche.present) {
      map['affiche'] = Variable<String>(affiche.value);
    }
    if (fond.present) {
      map['fond'] = Variable<String>(fond.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (synopsis.present) {
      map['synopsis'] = Variable<String>(synopsis.value);
    }
    if (casting.present) {
      map['casting'] = Variable<String>(casting.value);
    }
    if (annee.present) {
      map['annee'] = Variable<int>(annee.value);
    }
    if (note.present) {
      map['note'] = Variable<double>(note.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (ajouteLe.present) {
      map['ajoute_le'] = Variable<DateTime>(ajouteLe.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (detailsMajLe.present) {
      map['details_maj_le'] = Variable<DateTime>(detailsMajLe.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeriesCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('idFournisseur: $idFournisseur, ')
          ..write('idXtream: $idXtream, ')
          ..write('titre: $titre, ')
          ..write('titreNormalise: $titreNormalise, ')
          ..write('affiche: $affiche, ')
          ..write('fond: $fond, ')
          ..write('categorie: $categorie, ')
          ..write('synopsis: $synopsis, ')
          ..write('casting: $casting, ')
          ..write('annee: $annee, ')
          ..write('note: $note, ')
          ..write('genres: $genres, ')
          ..write('ajouteLe: $ajouteLe, ')
          ..write('position: $position, ')
          ..write('detailsMajLe: $detailsMajLe')
          ..write(')'))
        .toString();
  }
}

class $PlaybackProgressTable extends PlaybackProgress
    with TableInfo<$PlaybackProgressTable, PlaybackProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybackProgressTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _positionSMeta = const VerificationMeta(
    'positionS',
  );
  @override
  late final GeneratedColumn<int> positionS = GeneratedColumn<int>(
    'position_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dureeSMeta = const VerificationMeta('dureeS');
  @override
  late final GeneratedColumn<int> dureeS = GeneratedColumn<int>(
    'duree_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vuMeta = const VerificationMeta('vu');
  @override
  late final GeneratedColumn<bool> vu = GeneratedColumn<bool>(
    'vu',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vu" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  List<GeneratedColumn> get $columns => [
    sourceId,
    streamUrl,
    positionS,
    dureeS,
    vu,
    majLe,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybackProgressRow> instance, {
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
    if (data.containsKey('position_s')) {
      context.handle(
        _positionSMeta,
        positionS.isAcceptableOrUnknown(data['position_s']!, _positionSMeta),
      );
    } else if (isInserting) {
      context.missing(_positionSMeta);
    }
    if (data.containsKey('duree_s')) {
      context.handle(
        _dureeSMeta,
        dureeS.isAcceptableOrUnknown(data['duree_s']!, _dureeSMeta),
      );
    }
    if (data.containsKey('vu')) {
      context.handle(_vuMeta, vu.isAcceptableOrUnknown(data['vu']!, _vuMeta));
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
  Set<GeneratedColumn> get $primaryKey => {sourceId, streamUrl};
  @override
  PlaybackProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackProgressRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      streamUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_url'],
      )!,
      positionS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_s'],
      )!,
      dureeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duree_s'],
      ),
      vu: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vu'],
      )!,
      majLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}maj_le'],
      )!,
    );
  }

  @override
  $PlaybackProgressTable createAlias(String alias) {
    return $PlaybackProgressTable(attachedDatabase, alias);
  }
}

class PlaybackProgressRow extends DataClass
    implements Insertable<PlaybackProgressRow> {
  final int sourceId;
  final String streamUrl;
  final int positionS;
  final int? dureeS;

  /// Vu à plus de 90 % (RG9).
  final bool vu;
  final DateTime majLe;
  const PlaybackProgressRow({
    required this.sourceId,
    required this.streamUrl,
    required this.positionS,
    this.dureeS,
    required this.vu,
    required this.majLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<int>(sourceId);
    map['stream_url'] = Variable<String>(streamUrl);
    map['position_s'] = Variable<int>(positionS);
    if (!nullToAbsent || dureeS != null) {
      map['duree_s'] = Variable<int>(dureeS);
    }
    map['vu'] = Variable<bool>(vu);
    map['maj_le'] = Variable<DateTime>(majLe);
    return map;
  }

  PlaybackProgressCompanion toCompanion(bool nullToAbsent) {
    return PlaybackProgressCompanion(
      sourceId: Value(sourceId),
      streamUrl: Value(streamUrl),
      positionS: Value(positionS),
      dureeS: dureeS == null && nullToAbsent
          ? const Value.absent()
          : Value(dureeS),
      vu: Value(vu),
      majLe: Value(majLe),
    );
  }

  factory PlaybackProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackProgressRow(
      sourceId: serializer.fromJson<int>(json['sourceId']),
      streamUrl: serializer.fromJson<String>(json['streamUrl']),
      positionS: serializer.fromJson<int>(json['positionS']),
      dureeS: serializer.fromJson<int?>(json['dureeS']),
      vu: serializer.fromJson<bool>(json['vu']),
      majLe: serializer.fromJson<DateTime>(json['majLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<int>(sourceId),
      'streamUrl': serializer.toJson<String>(streamUrl),
      'positionS': serializer.toJson<int>(positionS),
      'dureeS': serializer.toJson<int?>(dureeS),
      'vu': serializer.toJson<bool>(vu),
      'majLe': serializer.toJson<DateTime>(majLe),
    };
  }

  PlaybackProgressRow copyWith({
    int? sourceId,
    String? streamUrl,
    int? positionS,
    Value<int?> dureeS = const Value.absent(),
    bool? vu,
    DateTime? majLe,
  }) => PlaybackProgressRow(
    sourceId: sourceId ?? this.sourceId,
    streamUrl: streamUrl ?? this.streamUrl,
    positionS: positionS ?? this.positionS,
    dureeS: dureeS.present ? dureeS.value : this.dureeS,
    vu: vu ?? this.vu,
    majLe: majLe ?? this.majLe,
  );
  PlaybackProgressRow copyWithCompanion(PlaybackProgressCompanion data) {
    return PlaybackProgressRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      streamUrl: data.streamUrl.present ? data.streamUrl.value : this.streamUrl,
      positionS: data.positionS.present ? data.positionS.value : this.positionS,
      dureeS: data.dureeS.present ? data.dureeS.value : this.dureeS,
      vu: data.vu.present ? data.vu.value : this.vu,
      majLe: data.majLe.present ? data.majLe.value : this.majLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackProgressRow(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('positionS: $positionS, ')
          ..write('dureeS: $dureeS, ')
          ..write('vu: $vu, ')
          ..write('majLe: $majLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(sourceId, streamUrl, positionS, dureeS, vu, majLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackProgressRow &&
          other.sourceId == this.sourceId &&
          other.streamUrl == this.streamUrl &&
          other.positionS == this.positionS &&
          other.dureeS == this.dureeS &&
          other.vu == this.vu &&
          other.majLe == this.majLe);
}

class PlaybackProgressCompanion extends UpdateCompanion<PlaybackProgressRow> {
  final Value<int> sourceId;
  final Value<String> streamUrl;
  final Value<int> positionS;
  final Value<int?> dureeS;
  final Value<bool> vu;
  final Value<DateTime> majLe;
  final Value<int> rowid;
  const PlaybackProgressCompanion({
    this.sourceId = const Value.absent(),
    this.streamUrl = const Value.absent(),
    this.positionS = const Value.absent(),
    this.dureeS = const Value.absent(),
    this.vu = const Value.absent(),
    this.majLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybackProgressCompanion.insert({
    required int sourceId,
    required String streamUrl,
    required int positionS,
    this.dureeS = const Value.absent(),
    this.vu = const Value.absent(),
    required DateTime majLe,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       streamUrl = Value(streamUrl),
       positionS = Value(positionS),
       majLe = Value(majLe);
  static Insertable<PlaybackProgressRow> custom({
    Expression<int>? sourceId,
    Expression<String>? streamUrl,
    Expression<int>? positionS,
    Expression<int>? dureeS,
    Expression<bool>? vu,
    Expression<DateTime>? majLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (streamUrl != null) 'stream_url': streamUrl,
      if (positionS != null) 'position_s': positionS,
      if (dureeS != null) 'duree_s': dureeS,
      if (vu != null) 'vu': vu,
      if (majLe != null) 'maj_le': majLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybackProgressCompanion copyWith({
    Value<int>? sourceId,
    Value<String>? streamUrl,
    Value<int>? positionS,
    Value<int?>? dureeS,
    Value<bool>? vu,
    Value<DateTime>? majLe,
    Value<int>? rowid,
  }) {
    return PlaybackProgressCompanion(
      sourceId: sourceId ?? this.sourceId,
      streamUrl: streamUrl ?? this.streamUrl,
      positionS: positionS ?? this.positionS,
      dureeS: dureeS ?? this.dureeS,
      vu: vu ?? this.vu,
      majLe: majLe ?? this.majLe,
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
    if (positionS.present) {
      map['position_s'] = Variable<int>(positionS.value);
    }
    if (dureeS.present) {
      map['duree_s'] = Variable<int>(dureeS.value);
    }
    if (vu.present) {
      map['vu'] = Variable<bool>(vu.value);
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
    return (StringBuffer('PlaybackProgressCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('streamUrl: $streamUrl, ')
          ..write('positionS: $positionS, ')
          ..write('dureeS: $dureeS, ')
          ..write('vu: $vu, ')
          ..write('majLe: $majLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $ChannelsTable channels = $ChannelsTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $HistoryTable history = $HistoryTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $EpgChannelsTable epgChannels = $EpgChannelsTable(this);
  late final $ProgrammesTable programmes = $ProgrammesTable(this);
  late final $VodItemsTable vodItems = $VodItemsTable(this);
  late final $VodDetailsTable vodDetails = $VodDetailsTable(this);
  late final $SeriesTable series = $SeriesTable(this);
  late final $PlaybackProgressTable playbackProgress = $PlaybackProgressTable(
    this,
  );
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
  late final Index epgChannelsSourceTvg = Index(
    'epg_channels_source_tvg',
    'CREATE UNIQUE INDEX epg_channels_source_tvg ON epg_channels (ifnull(source_id, 0), tvg_id)',
  );
  late final Index epgChannelsSourceCle = Index(
    'epg_channels_source_cle',
    'CREATE INDEX epg_channels_source_cle ON epg_channels (source_id, cle)',
  );
  late final Index programmesChaineDebut = Index(
    'programmes_chaine_debut',
    'CREATE INDEX programmes_chaine_debut ON programmes (epg_channel_id, debut_utc)',
  );
  late final Index vodItemsSourceCategorie = Index(
    'vod_items_source_categorie',
    'CREATE INDEX vod_items_source_categorie ON vod_items (source_id, categorie)',
  );
  late final Index vodItemsSeries = Index(
    'vod_items_series',
    'CREATE INDEX vod_items_series ON vod_items (series_id)',
  );
  late final Index vodItemsLatest = Index(
    'vod_items_latest',
    'CREATE INDEX vod_items_latest ON vod_items (type, ajoute_le DESC,(CASE WHEN ajoute_le IS NULL THEN 0 ELSE CAST(substr(stream_url, length(rtrim(stream_url, \'0123456789.abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ\')) + 1) AS INTEGER) END)DESC, source_id, position)',
  );
  late final Index seriesLatest = Index(
    'series_latest',
    'CREATE INDEX series_latest ON series (ajoute_le DESC, source_id, position)',
  );
  late final Index playbackProgressMajLe = Index(
    'playback_progress_maj_le',
    'CREATE INDEX playback_progress_maj_le ON playback_progress (maj_le)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sources,
    channels,
    favorites,
    history,
    settings,
    epgChannels,
    programmes,
    vodItems,
    vodDetails,
    series,
    playbackProgress,
    sourcesNomUnique,
    channelsTvgId,
    favoritesAjouteLe,
    historyVuLe,
    epgChannelsSourceTvg,
    epgChannelsSourceCle,
    programmesChaineDebut,
    vodItemsSourceCategorie,
    vodItemsSeries,
    vodItemsLatest,
    seriesLatest,
    playbackProgressMajLe,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('epg_channels', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'epg_channels',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('programmes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('vod_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('vod_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('series', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playback_progress', kind: UpdateKind.delete)],
    ),
  ]);
}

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
  Value<String?> statutCompte,
  Value<DateTime?> expireLe,
  Value<int?> connexionsMax,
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
  Value<String?> statutCompte,
  Value<DateTime?> expireLe,
  Value<int?> connexionsMax,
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

  static MultiTypedResultKey<$EpgChannelsTable, List<EpgChannelRow>>
  _epgChannelsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.epgChannels,
    aliasName: 'sources__id__epg_channels__source_id',
  );

  $$EpgChannelsTableProcessedTableManager get epgChannelsRefs {
    final manager = $$EpgChannelsTableTableManager(
      $_db,
      $_db.epgChannels,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_epgChannelsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VodItemsTable, List<VodItemRow>>
  _vodItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.vodItems,
    aliasName: 'sources__id__vod_items__source_id',
  );

  $$VodItemsTableProcessedTableManager get vodItemsRefs {
    final manager = $$VodItemsTableTableManager(
      $_db,
      $_db.vodItems,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_vodItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VodDetailsTable, List<VodDetailsRow>>
  _vodDetailsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.vodDetails,
    aliasName: 'sources__id__vod_details__source_id',
  );

  $$VodDetailsTableProcessedTableManager get vodDetailsRefs {
    final manager = $$VodDetailsTableTableManager(
      $_db,
      $_db.vodDetails,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_vodDetailsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SeriesTable, List<SeriesRow>> _seriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.series,
    aliasName: 'sources__id__series__source_id',
  );

  $$SeriesTableProcessedTableManager get seriesRefs {
    final manager = $$SeriesTableTableManager(
      $_db,
      $_db.series,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_seriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlaybackProgressTable, List<PlaybackProgressRow>>
  _playbackProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playbackProgress,
    aliasName: 'sources__id__playback_progress__source_id',
  );

  $$PlaybackProgressTableProcessedTableManager get playbackProgressRefs {
    final manager = $$PlaybackProgressTableTableManager(
      $_db,
      $_db.playbackProgress,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playbackProgressRefsTable($_db),
    );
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

  ColumnFilters<String> get statutCompte => $composableBuilder(
    column: $table.statutCompte,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expireLe => $composableBuilder(
    column: $table.expireLe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get connexionsMax => $composableBuilder(
    column: $table.connexionsMax,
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

  Expression<bool> epgChannelsRefs(
    Expression<bool> Function($$EpgChannelsTableFilterComposer f) f,
  ) {
    final $$EpgChannelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.epgChannels,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpgChannelsTableFilterComposer(
            $db: $db,
            $table: $db.epgChannels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vodItemsRefs(
    Expression<bool> Function($$VodItemsTableFilterComposer f) f,
  ) {
    final $$VodItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vodItems,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VodItemsTableFilterComposer(
            $db: $db,
            $table: $db.vodItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vodDetailsRefs(
    Expression<bool> Function($$VodDetailsTableFilterComposer f) f,
  ) {
    final $$VodDetailsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vodDetails,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VodDetailsTableFilterComposer(
            $db: $db,
            $table: $db.vodDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> seriesRefs(
    Expression<bool> Function($$SeriesTableFilterComposer f) f,
  ) {
    final $$SeriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.series,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableFilterComposer(
            $db: $db,
            $table: $db.series,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playbackProgressRefs(
    Expression<bool> Function($$PlaybackProgressTableFilterComposer f) f,
  ) {
    final $$PlaybackProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbackProgress,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybackProgressTableFilterComposer(
            $db: $db,
            $table: $db.playbackProgress,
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

  ColumnOrderings<String> get statutCompte => $composableBuilder(
    column: $table.statutCompte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expireLe => $composableBuilder(
    column: $table.expireLe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get connexionsMax => $composableBuilder(
    column: $table.connexionsMax,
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

  GeneratedColumn<String> get statutCompte => $composableBuilder(
    column: $table.statutCompte,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expireLe =>
      $composableBuilder(column: $table.expireLe, builder: (column) => column);

  GeneratedColumn<int> get connexionsMax => $composableBuilder(
    column: $table.connexionsMax,
    builder: (column) => column,
  );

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

  Expression<T> epgChannelsRefs<T extends Object>(
    Expression<T> Function($$EpgChannelsTableAnnotationComposer a) f,
  ) {
    final $$EpgChannelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.epgChannels,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpgChannelsTableAnnotationComposer(
            $db: $db,
            $table: $db.epgChannels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vodItemsRefs<T extends Object>(
    Expression<T> Function($$VodItemsTableAnnotationComposer a) f,
  ) {
    final $$VodItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vodItems,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VodItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.vodItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vodDetailsRefs<T extends Object>(
    Expression<T> Function($$VodDetailsTableAnnotationComposer a) f,
  ) {
    final $$VodDetailsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vodDetails,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VodDetailsTableAnnotationComposer(
            $db: $db,
            $table: $db.vodDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> seriesRefs<T extends Object>(
    Expression<T> Function($$SeriesTableAnnotationComposer a) f,
  ) {
    final $$SeriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.series,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableAnnotationComposer(
            $db: $db,
            $table: $db.series,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playbackProgressRefs<T extends Object>(
    Expression<T> Function($$PlaybackProgressTableAnnotationComposer a) f,
  ) {
    final $$PlaybackProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playbackProgress,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaybackProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.playbackProgress,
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
            bool epgChannelsRefs,
            bool vodItemsRefs,
            bool vodDetailsRefs,
            bool seriesRefs,
            bool playbackProgressRefs,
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
                Value<String?> statutCompte = const Value.absent(),
                Value<DateTime?> expireLe = const Value.absent(),
                Value<int?> connexionsMax = const Value.absent(),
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
                statutCompte: statutCompte,
                expireLe: expireLe,
                connexionsMax: connexionsMax,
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
                Value<String?> statutCompte = const Value.absent(),
                Value<DateTime?> expireLe = const Value.absent(),
                Value<int?> connexionsMax = const Value.absent(),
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
                statutCompte: statutCompte,
                expireLe: expireLe,
                connexionsMax: connexionsMax,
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
                epgChannelsRefs = false,
                vodItemsRefs = false,
                vodDetailsRefs = false,
                seriesRefs = false,
                playbackProgressRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (channelsRefs) db.channels,
                    if (favoritesRefs) db.favorites,
                    if (historyRefs) db.history,
                    if (epgChannelsRefs) db.epgChannels,
                    if (vodItemsRefs) db.vodItems,
                    if (vodDetailsRefs) db.vodDetails,
                    if (seriesRefs) db.series,
                    if (playbackProgressRefs) db.playbackProgress,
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
                      if (epgChannelsRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          EpgChannelRow,
                          $EpgChannelsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._epgChannelsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).epgChannelsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (vodItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          VodItemRow,
                          $VodItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._vodItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).vodItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (vodDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          VodDetailsRow,
                          $VodDetailsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._vodDetailsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).vodDetailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (seriesRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          SeriesRow,
                          $SeriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._seriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).seriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (playbackProgressRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceRow,
                          $SourcesTable,
                          PlaybackProgressRow,
                          $PlaybackProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourcesTableReferences
                              ._playbackProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).playbackProgressRefs,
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
        bool epgChannelsRefs,
        bool vodItemsRefs,
        bool vodDetailsRefs,
        bool seriesRefs,
        bool playbackProgressRefs,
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
  Value<String?> cleEpg,
  Value<int?> epgChannelId,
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
  Value<String?> cleEpg,
  Value<int?> epgChannelId,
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

  ColumnFilters<String> get cleEpg => $composableBuilder(
    column: $table.cleEpg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get epgChannelId => $composableBuilder(
    column: $table.epgChannelId,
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

  ColumnOrderings<String> get cleEpg => $composableBuilder(
    column: $table.cleEpg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get epgChannelId => $composableBuilder(
    column: $table.epgChannelId,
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

  GeneratedColumn<String> get cleEpg =>
      $composableBuilder(column: $table.cleEpg, builder: (column) => column);

  GeneratedColumn<int> get epgChannelId => $composableBuilder(
    column: $table.epgChannelId,
    builder: (column) => column,
  );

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
                Value<String?> cleEpg = const Value.absent(),
                Value<int?> epgChannelId = const Value.absent(),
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
                cleEpg: cleEpg,
                epgChannelId: epgChannelId,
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
                Value<String?> cleEpg = const Value.absent(),
                Value<int?> epgChannelId = const Value.absent(),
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
                cleEpg: cleEpg,
                epgChannelId: epgChannelId,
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
typedef $$EpgChannelsTableCreateCompanionBuilder =
    EpgChannelsCompanion Function({
      Value<int> id,
      Value<int?> sourceId,
      required String tvgId,
      Value<String?> nom,
      Value<String?> logo,
      Value<String?> cle,
    });
typedef $$EpgChannelsTableUpdateCompanionBuilder =
    EpgChannelsCompanion Function({
      Value<int> id,
      Value<int?> sourceId,
      Value<String> tvgId,
      Value<String?> nom,
      Value<String?> logo,
      Value<String?> cle,
    });

final class $$EpgChannelsTableReferences
    extends BaseReferences<_$AppDatabase, $EpgChannelsTable, EpgChannelRow> {
  $$EpgChannelsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('epg_channels__source_id__sources__id');

  $$SourcesTableProcessedTableManager? get sourceId {
    final $_column = $_itemColumn<int>('source_id');
    if ($_column == null) return null;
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

  static MultiTypedResultKey<$ProgrammesTable, List<ProgrammeRow>>
  _programmesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.programmes,
    aliasName: 'epg_channels__id__programmes__epg_channel_id',
  );

  $$ProgrammesTableProcessedTableManager get programmesRefs {
    final manager = $$ProgrammesTableTableManager(
      $_db,
      $_db.programmes,
    ).filter((f) => f.epgChannelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_programmesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EpgChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $EpgChannelsTable> {
  $$EpgChannelsTableFilterComposer({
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

  ColumnFilters<String> get tvgId => $composableBuilder(
    column: $table.tvgId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cle => $composableBuilder(
    column: $table.cle,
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

  Expression<bool> programmesRefs(
    Expression<bool> Function($$ProgrammesTableFilterComposer f) f,
  ) {
    final $$ProgrammesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.programmes,
      getReferencedColumn: (t) => t.epgChannelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgrammesTableFilterComposer(
            $db: $db,
            $table: $db.programmes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EpgChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $EpgChannelsTable> {
  $$EpgChannelsTableOrderingComposer({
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

  ColumnOrderings<String> get tvgId => $composableBuilder(
    column: $table.tvgId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cle => $composableBuilder(
    column: $table.cle,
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

class $$EpgChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpgChannelsTable> {
  $$EpgChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tvgId =>
      $composableBuilder(column: $table.tvgId, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);

  GeneratedColumn<String> get cle =>
      $composableBuilder(column: $table.cle, builder: (column) => column);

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

  Expression<T> programmesRefs<T extends Object>(
    Expression<T> Function($$ProgrammesTableAnnotationComposer a) f,
  ) {
    final $$ProgrammesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.programmes,
      getReferencedColumn: (t) => t.epgChannelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgrammesTableAnnotationComposer(
            $db: $db,
            $table: $db.programmes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EpgChannelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpgChannelsTable,
          EpgChannelRow,
          $$EpgChannelsTableFilterComposer,
          $$EpgChannelsTableOrderingComposer,
          $$EpgChannelsTableAnnotationComposer,
          $$EpgChannelsTableCreateCompanionBuilder,
          $$EpgChannelsTableUpdateCompanionBuilder,
          (EpgChannelRow, $$EpgChannelsTableReferences),
          EpgChannelRow,
          PrefetchHooks Function({bool sourceId, bool programmesRefs})
        > {
  $$EpgChannelsTableTableManager(_$AppDatabase db, $EpgChannelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpgChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpgChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpgChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<String> tvgId = const Value.absent(),
                Value<String?> nom = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> cle = const Value.absent(),
              }) => EpgChannelsCompanion(
                id: id,
                sourceId: sourceId,
                tvgId: tvgId,
                nom: nom,
                logo: logo,
                cle: cle,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                required String tvgId,
                Value<String?> nom = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> cle = const Value.absent(),
              }) => EpgChannelsCompanion.insert(
                id: id,
                sourceId: sourceId,
                tvgId: tvgId,
                nom: nom,
                logo: logo,
                cle: cle,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpgChannelsTable, EpgChannelRow>(table),
                  $$EpgChannelsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceId = false, programmesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (programmesRefs) db.programmes],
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
                        referencedTable: $$EpgChannelsTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$EpgChannelsTableReferences
                            ._sourceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (programmesRefs)
                    await $_getPrefetchedDataByColumns<
                      EpgChannelRow,
                      $EpgChannelsTable,
                      ProgrammeRow,
                      $ProgrammesTable
                    >(
                      currentTable: table,
                      referencedTable: $$EpgChannelsTableReferences
                          ._programmesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EpgChannelsTableReferences(
                            db,
                            table,
                            p0,
                          ).programmesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'epg_channel_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EpgChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpgChannelsTable,
      EpgChannelRow,
      $$EpgChannelsTableFilterComposer,
      $$EpgChannelsTableOrderingComposer,
      $$EpgChannelsTableAnnotationComposer,
      $$EpgChannelsTableCreateCompanionBuilder,
      $$EpgChannelsTableUpdateCompanionBuilder,
      (EpgChannelRow, $$EpgChannelsTableReferences),
      EpgChannelRow,
      PrefetchHooks Function({bool sourceId, bool programmesRefs})
    >;
typedef $$ProgrammesTableCreateCompanionBuilder = ProgrammesCompanion Function({
  Value<int> id,
  required int epgChannelId,
  required DateTime debutUtc,
  required DateTime finUtc,
  required String titre,
  Value<String?> description,
  Value<String?> categorie,
  Value<String?> image,
  Value<String?> titreNormalise,
});
typedef $$ProgrammesTableUpdateCompanionBuilder = ProgrammesCompanion Function({
  Value<int> id,
  Value<int> epgChannelId,
  Value<DateTime> debutUtc,
  Value<DateTime> finUtc,
  Value<String> titre,
  Value<String?> description,
  Value<String?> categorie,
  Value<String?> image,
  Value<String?> titreNormalise,
});

final class $$ProgrammesTableReferences
    extends BaseReferences<_$AppDatabase, $ProgrammesTable, ProgrammeRow> {
  $$ProgrammesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EpgChannelsTable _epgChannelIdTable(_$AppDatabase db) => db
      .epgChannels
      .createAlias('programmes__epg_channel_id__epg_channels__id');

  $$EpgChannelsTableProcessedTableManager get epgChannelId {
    final $_column = $_itemColumn<int>('epg_channel_id')!;

    final manager = $$EpgChannelsTableTableManager(
      $_db,
      $_db.epgChannels,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_epgChannelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProgrammesTableFilterComposer
    extends Composer<_$AppDatabase, $ProgrammesTable> {
  $$ProgrammesTableFilterComposer({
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

  ColumnFilters<DateTime> get debutUtc => $composableBuilder(
    column: $table.debutUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finUtc => $composableBuilder(
    column: $table.finUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => ColumnFilters(column),
  );

  $$EpgChannelsTableFilterComposer get epgChannelId {
    final $$EpgChannelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.epgChannelId,
      referencedTable: $db.epgChannels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpgChannelsTableFilterComposer(
            $db: $db,
            $table: $db.epgChannels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgrammesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgrammesTable> {
  $$ProgrammesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get debutUtc => $composableBuilder(
    column: $table.debutUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finUtc => $composableBuilder(
    column: $table.finUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => ColumnOrderings(column),
  );

  $$EpgChannelsTableOrderingComposer get epgChannelId {
    final $$EpgChannelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.epgChannelId,
      referencedTable: $db.epgChannels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpgChannelsTableOrderingComposer(
            $db: $db,
            $table: $db.epgChannels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgrammesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgrammesTable> {
  $$ProgrammesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get debutUtc =>
      $composableBuilder(column: $table.debutUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get finUtc =>
      $composableBuilder(column: $table.finUtc, builder: (column) => column);

  GeneratedColumn<String> get titre =>
      $composableBuilder(column: $table.titre, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => column,
  );

  $$EpgChannelsTableAnnotationComposer get epgChannelId {
    final $$EpgChannelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.epgChannelId,
      referencedTable: $db.epgChannels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpgChannelsTableAnnotationComposer(
            $db: $db,
            $table: $db.epgChannels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgrammesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgrammesTable,
          ProgrammeRow,
          $$ProgrammesTableFilterComposer,
          $$ProgrammesTableOrderingComposer,
          $$ProgrammesTableAnnotationComposer,
          $$ProgrammesTableCreateCompanionBuilder,
          $$ProgrammesTableUpdateCompanionBuilder,
          (ProgrammeRow, $$ProgrammesTableReferences),
          ProgrammeRow,
          PrefetchHooks Function({bool epgChannelId})
        > {
  $$ProgrammesTableTableManager(_$AppDatabase db, $ProgrammesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgrammesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgrammesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgrammesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> epgChannelId = const Value.absent(),
                Value<DateTime> debutUtc = const Value.absent(),
                Value<DateTime> finUtc = const Value.absent(),
                Value<String> titre = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> categorie = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> titreNormalise = const Value.absent(),
              }) => ProgrammesCompanion(
                id: id,
                epgChannelId: epgChannelId,
                debutUtc: debutUtc,
                finUtc: finUtc,
                titre: titre,
                description: description,
                categorie: categorie,
                image: image,
                titreNormalise: titreNormalise,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int epgChannelId,
                required DateTime debutUtc,
                required DateTime finUtc,
                required String titre,
                Value<String?> description = const Value.absent(),
                Value<String?> categorie = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> titreNormalise = const Value.absent(),
              }) => ProgrammesCompanion.insert(
                id: id,
                epgChannelId: epgChannelId,
                debutUtc: debutUtc,
                finUtc: finUtc,
                titre: titre,
                description: description,
                categorie: categorie,
                image: image,
                titreNormalise: titreNormalise,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgrammesTable, ProgrammeRow>(table),
                  $$ProgrammesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({epgChannelId = false}) {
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
                    if (epgChannelId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.epgChannelId,
                        referencedTable: $$ProgrammesTableReferences
                            ._epgChannelIdTable(db),
                        referencedColumn: $$ProgrammesTableReferences
                            ._epgChannelIdTable(db)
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

typedef $$ProgrammesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgrammesTable,
      ProgrammeRow,
      $$ProgrammesTableFilterComposer,
      $$ProgrammesTableOrderingComposer,
      $$ProgrammesTableAnnotationComposer,
      $$ProgrammesTableCreateCompanionBuilder,
      $$ProgrammesTableUpdateCompanionBuilder,
      (ProgrammeRow, $$ProgrammesTableReferences),
      ProgrammeRow,
      PrefetchHooks Function({bool epgChannelId})
    >;
typedef $$VodItemsTableCreateCompanionBuilder = VodItemsCompanion Function({
  Value<int> id,
  required int sourceId,
  required VodKind type,
  required String streamUrl,
  required String titre,
  required String titreNormalise,
  Value<String?> affiche,
  Value<String?> categorie,
  Value<int?> annee,
  Value<int?> dureeS,
  Value<double?> note,
  Value<String?> extension,
  Value<int?> seriesId,
  Value<int?> saison,
  Value<int?> episode,
  Value<String?> genres,
  Value<String?> qualite,
  Value<DateTime?> sortieLe,
  Value<DateTime?> ajouteLe,
  required int position,
});
typedef $$VodItemsTableUpdateCompanionBuilder = VodItemsCompanion Function({
  Value<int> id,
  Value<int> sourceId,
  Value<VodKind> type,
  Value<String> streamUrl,
  Value<String> titre,
  Value<String> titreNormalise,
  Value<String?> affiche,
  Value<String?> categorie,
  Value<int?> annee,
  Value<int?> dureeS,
  Value<double?> note,
  Value<String?> extension,
  Value<int?> seriesId,
  Value<int?> saison,
  Value<int?> episode,
  Value<String?> genres,
  Value<String?> qualite,
  Value<DateTime?> sortieLe,
  Value<DateTime?> ajouteLe,
  Value<int> position,
});

final class $$VodItemsTableReferences
    extends BaseReferences<_$AppDatabase, $VodItemsTable, VodItemRow> {
  $$VodItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('vod_items__source_id__sources__id');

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

class $$VodItemsTableFilterComposer
    extends Composer<_$AppDatabase, $VodItemsTable> {
  $$VodItemsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<VodKind, VodKind, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get affiche => $composableBuilder(
    column: $table.affiche,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dureeS => $composableBuilder(
    column: $table.dureeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saison => $composableBuilder(
    column: $table.saison,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualite => $composableBuilder(
    column: $table.qualite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sortieLe => $composableBuilder(
    column: $table.sortieLe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ajouteLe => $composableBuilder(
    column: $table.ajouteLe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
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

class $$VodItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $VodItemsTable> {
  $$VodItemsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streamUrl => $composableBuilder(
    column: $table.streamUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get affiche => $composableBuilder(
    column: $table.affiche,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dureeS => $composableBuilder(
    column: $table.dureeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saison => $composableBuilder(
    column: $table.saison,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualite => $composableBuilder(
    column: $table.qualite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sortieLe => $composableBuilder(
    column: $table.sortieLe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ajouteLe => $composableBuilder(
    column: $table.ajouteLe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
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

class $$VodItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VodItemsTable> {
  $$VodItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VodKind, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get streamUrl =>
      $composableBuilder(column: $table.streamUrl, builder: (column) => column);

  GeneratedColumn<String> get titre =>
      $composableBuilder(column: $table.titre, builder: (column) => column);

  GeneratedColumn<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get affiche =>
      $composableBuilder(column: $table.affiche, builder: (column) => column);

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<int> get annee =>
      $composableBuilder(column: $table.annee, builder: (column) => column);

  GeneratedColumn<int> get dureeS =>
      $composableBuilder(column: $table.dureeS, builder: (column) => column);

  GeneratedColumn<double> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get extension =>
      $composableBuilder(column: $table.extension, builder: (column) => column);

  GeneratedColumn<int> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumn<int> get saison =>
      $composableBuilder(column: $table.saison, builder: (column) => column);

  GeneratedColumn<int> get episode =>
      $composableBuilder(column: $table.episode, builder: (column) => column);

  GeneratedColumn<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<String> get qualite =>
      $composableBuilder(column: $table.qualite, builder: (column) => column);

  GeneratedColumn<DateTime> get sortieLe =>
      $composableBuilder(column: $table.sortieLe, builder: (column) => column);

  GeneratedColumn<DateTime> get ajouteLe =>
      $composableBuilder(column: $table.ajouteLe, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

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

class $$VodItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VodItemsTable,
          VodItemRow,
          $$VodItemsTableFilterComposer,
          $$VodItemsTableOrderingComposer,
          $$VodItemsTableAnnotationComposer,
          $$VodItemsTableCreateCompanionBuilder,
          $$VodItemsTableUpdateCompanionBuilder,
          (VodItemRow, $$VodItemsTableReferences),
          VodItemRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$VodItemsTableTableManager(_$AppDatabase db, $VodItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VodItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VodItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VodItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<VodKind> type = const Value.absent(),
                Value<String> streamUrl = const Value.absent(),
                Value<String> titre = const Value.absent(),
                Value<String> titreNormalise = const Value.absent(),
                Value<String?> affiche = const Value.absent(),
                Value<String?> categorie = const Value.absent(),
                Value<int?> annee = const Value.absent(),
                Value<int?> dureeS = const Value.absent(),
                Value<double?> note = const Value.absent(),
                Value<String?> extension = const Value.absent(),
                Value<int?> seriesId = const Value.absent(),
                Value<int?> saison = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<String?> genres = const Value.absent(),
                Value<String?> qualite = const Value.absent(),
                Value<DateTime?> sortieLe = const Value.absent(),
                Value<DateTime?> ajouteLe = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => VodItemsCompanion(
                id: id,
                sourceId: sourceId,
                type: type,
                streamUrl: streamUrl,
                titre: titre,
                titreNormalise: titreNormalise,
                affiche: affiche,
                categorie: categorie,
                annee: annee,
                dureeS: dureeS,
                note: note,
                extension: extension,
                seriesId: seriesId,
                saison: saison,
                episode: episode,
                genres: genres,
                qualite: qualite,
                sortieLe: sortieLe,
                ajouteLe: ajouteLe,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sourceId,
                required VodKind type,
                required String streamUrl,
                required String titre,
                required String titreNormalise,
                Value<String?> affiche = const Value.absent(),
                Value<String?> categorie = const Value.absent(),
                Value<int?> annee = const Value.absent(),
                Value<int?> dureeS = const Value.absent(),
                Value<double?> note = const Value.absent(),
                Value<String?> extension = const Value.absent(),
                Value<int?> seriesId = const Value.absent(),
                Value<int?> saison = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<String?> genres = const Value.absent(),
                Value<String?> qualite = const Value.absent(),
                Value<DateTime?> sortieLe = const Value.absent(),
                Value<DateTime?> ajouteLe = const Value.absent(),
                required int position,
              }) => VodItemsCompanion.insert(
                id: id,
                sourceId: sourceId,
                type: type,
                streamUrl: streamUrl,
                titre: titre,
                titreNormalise: titreNormalise,
                affiche: affiche,
                categorie: categorie,
                annee: annee,
                dureeS: dureeS,
                note: note,
                extension: extension,
                seriesId: seriesId,
                saison: saison,
                episode: episode,
                genres: genres,
                qualite: qualite,
                sortieLe: sortieLe,
                ajouteLe: ajouteLe,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VodItemsTable, VodItemRow>(table),
                  $$VodItemsTableReferences(db, table, e),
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
                        referencedTable: $$VodItemsTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$VodItemsTableReferences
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

typedef $$VodItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VodItemsTable,
      VodItemRow,
      $$VodItemsTableFilterComposer,
      $$VodItemsTableOrderingComposer,
      $$VodItemsTableAnnotationComposer,
      $$VodItemsTableCreateCompanionBuilder,
      $$VodItemsTableUpdateCompanionBuilder,
      (VodItemRow, $$VodItemsTableReferences),
      VodItemRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$VodDetailsTableCreateCompanionBuilder = VodDetailsCompanion Function({
  required int sourceId,
  required String streamUrl,
  Value<String?> synopsis,
  Value<String?> casting,
  Value<String?> realisateur,
  Value<String?> genre,
  Value<String?> bandeAnnonce,
  Value<int?> dureeS,
  Value<int?> annee,
  Value<double?> note,
  Value<String?> fond,
  Value<String?> qualite,
  Value<DateTime?> sortieLe,
  required DateTime majLe,
  Value<int> rowid,
});
typedef $$VodDetailsTableUpdateCompanionBuilder = VodDetailsCompanion Function({
  Value<int> sourceId,
  Value<String> streamUrl,
  Value<String?> synopsis,
  Value<String?> casting,
  Value<String?> realisateur,
  Value<String?> genre,
  Value<String?> bandeAnnonce,
  Value<int?> dureeS,
  Value<int?> annee,
  Value<double?> note,
  Value<String?> fond,
  Value<String?> qualite,
  Value<DateTime?> sortieLe,
  Value<DateTime> majLe,
  Value<int> rowid,
});

final class $$VodDetailsTableReferences
    extends BaseReferences<_$AppDatabase, $VodDetailsTable, VodDetailsRow> {
  $$VodDetailsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('vod_details__source_id__sources__id');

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

class $$VodDetailsTableFilterComposer
    extends Composer<_$AppDatabase, $VodDetailsTable> {
  $$VodDetailsTableFilterComposer({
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

  ColumnFilters<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get casting => $composableBuilder(
    column: $table.casting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realisateur => $composableBuilder(
    column: $table.realisateur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bandeAnnonce => $composableBuilder(
    column: $table.bandeAnnonce,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dureeS => $composableBuilder(
    column: $table.dureeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fond => $composableBuilder(
    column: $table.fond,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualite => $composableBuilder(
    column: $table.qualite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sortieLe => $composableBuilder(
    column: $table.sortieLe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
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

class $$VodDetailsTableOrderingComposer
    extends Composer<_$AppDatabase, $VodDetailsTable> {
  $$VodDetailsTableOrderingComposer({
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

  ColumnOrderings<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get casting => $composableBuilder(
    column: $table.casting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realisateur => $composableBuilder(
    column: $table.realisateur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bandeAnnonce => $composableBuilder(
    column: $table.bandeAnnonce,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dureeS => $composableBuilder(
    column: $table.dureeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fond => $composableBuilder(
    column: $table.fond,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualite => $composableBuilder(
    column: $table.qualite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sortieLe => $composableBuilder(
    column: $table.sortieLe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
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

class $$VodDetailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VodDetailsTable> {
  $$VodDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get streamUrl =>
      $composableBuilder(column: $table.streamUrl, builder: (column) => column);

  GeneratedColumn<String> get synopsis =>
      $composableBuilder(column: $table.synopsis, builder: (column) => column);

  GeneratedColumn<String> get casting =>
      $composableBuilder(column: $table.casting, builder: (column) => column);

  GeneratedColumn<String> get realisateur => $composableBuilder(
    column: $table.realisateur,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get bandeAnnonce => $composableBuilder(
    column: $table.bandeAnnonce,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dureeS =>
      $composableBuilder(column: $table.dureeS, builder: (column) => column);

  GeneratedColumn<int> get annee =>
      $composableBuilder(column: $table.annee, builder: (column) => column);

  GeneratedColumn<double> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get fond =>
      $composableBuilder(column: $table.fond, builder: (column) => column);

  GeneratedColumn<String> get qualite =>
      $composableBuilder(column: $table.qualite, builder: (column) => column);

  GeneratedColumn<DateTime> get sortieLe =>
      $composableBuilder(column: $table.sortieLe, builder: (column) => column);

  GeneratedColumn<DateTime> get majLe =>
      $composableBuilder(column: $table.majLe, builder: (column) => column);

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

class $$VodDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VodDetailsTable,
          VodDetailsRow,
          $$VodDetailsTableFilterComposer,
          $$VodDetailsTableOrderingComposer,
          $$VodDetailsTableAnnotationComposer,
          $$VodDetailsTableCreateCompanionBuilder,
          $$VodDetailsTableUpdateCompanionBuilder,
          (VodDetailsRow, $$VodDetailsTableReferences),
          VodDetailsRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$VodDetailsTableTableManager(_$AppDatabase db, $VodDetailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VodDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VodDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VodDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sourceId = const Value.absent(),
                Value<String> streamUrl = const Value.absent(),
                Value<String?> synopsis = const Value.absent(),
                Value<String?> casting = const Value.absent(),
                Value<String?> realisateur = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> bandeAnnonce = const Value.absent(),
                Value<int?> dureeS = const Value.absent(),
                Value<int?> annee = const Value.absent(),
                Value<double?> note = const Value.absent(),
                Value<String?> fond = const Value.absent(),
                Value<String?> qualite = const Value.absent(),
                Value<DateTime?> sortieLe = const Value.absent(),
                Value<DateTime> majLe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VodDetailsCompanion(
                sourceId: sourceId,
                streamUrl: streamUrl,
                synopsis: synopsis,
                casting: casting,
                realisateur: realisateur,
                genre: genre,
                bandeAnnonce: bandeAnnonce,
                dureeS: dureeS,
                annee: annee,
                note: note,
                fond: fond,
                qualite: qualite,
                sortieLe: sortieLe,
                majLe: majLe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int sourceId,
                required String streamUrl,
                Value<String?> synopsis = const Value.absent(),
                Value<String?> casting = const Value.absent(),
                Value<String?> realisateur = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> bandeAnnonce = const Value.absent(),
                Value<int?> dureeS = const Value.absent(),
                Value<int?> annee = const Value.absent(),
                Value<double?> note = const Value.absent(),
                Value<String?> fond = const Value.absent(),
                Value<String?> qualite = const Value.absent(),
                Value<DateTime?> sortieLe = const Value.absent(),
                required DateTime majLe,
                Value<int> rowid = const Value.absent(),
              }) => VodDetailsCompanion.insert(
                sourceId: sourceId,
                streamUrl: streamUrl,
                synopsis: synopsis,
                casting: casting,
                realisateur: realisateur,
                genre: genre,
                bandeAnnonce: bandeAnnonce,
                dureeS: dureeS,
                annee: annee,
                note: note,
                fond: fond,
                qualite: qualite,
                sortieLe: sortieLe,
                majLe: majLe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VodDetailsTable, VodDetailsRow>(table),
                  $$VodDetailsTableReferences(db, table, e),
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
                        referencedTable: $$VodDetailsTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$VodDetailsTableReferences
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

typedef $$VodDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VodDetailsTable,
      VodDetailsRow,
      $$VodDetailsTableFilterComposer,
      $$VodDetailsTableOrderingComposer,
      $$VodDetailsTableAnnotationComposer,
      $$VodDetailsTableCreateCompanionBuilder,
      $$VodDetailsTableUpdateCompanionBuilder,
      (VodDetailsRow, $$VodDetailsTableReferences),
      VodDetailsRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$SeriesTableCreateCompanionBuilder = SeriesCompanion Function({
  Value<int> id,
  required int sourceId,
  required String idFournisseur,
  Value<String?> idXtream,
  required String titre,
  required String titreNormalise,
  Value<String?> affiche,
  Value<String?> fond,
  Value<String?> categorie,
  Value<String?> synopsis,
  Value<String?> casting,
  Value<int?> annee,
  Value<double?> note,
  Value<String?> genres,
  Value<DateTime?> ajouteLe,
  required int position,
  Value<DateTime?> detailsMajLe,
});
typedef $$SeriesTableUpdateCompanionBuilder = SeriesCompanion Function({
  Value<int> id,
  Value<int> sourceId,
  Value<String> idFournisseur,
  Value<String?> idXtream,
  Value<String> titre,
  Value<String> titreNormalise,
  Value<String?> affiche,
  Value<String?> fond,
  Value<String?> categorie,
  Value<String?> synopsis,
  Value<String?> casting,
  Value<int?> annee,
  Value<double?> note,
  Value<String?> genres,
  Value<DateTime?> ajouteLe,
  Value<int> position,
  Value<DateTime?> detailsMajLe,
});

final class $$SeriesTableReferences
    extends BaseReferences<_$AppDatabase, $SeriesTable, SeriesRow> {
  $$SeriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('series__source_id__sources__id');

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

class $$SeriesTableFilterComposer
    extends Composer<_$AppDatabase, $SeriesTable> {
  $$SeriesTableFilterComposer({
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

  ColumnFilters<String> get idFournisseur => $composableBuilder(
    column: $table.idFournisseur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idXtream => $composableBuilder(
    column: $table.idXtream,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get affiche => $composableBuilder(
    column: $table.affiche,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fond => $composableBuilder(
    column: $table.fond,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get casting => $composableBuilder(
    column: $table.casting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ajouteLe => $composableBuilder(
    column: $table.ajouteLe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detailsMajLe => $composableBuilder(
    column: $table.detailsMajLe,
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

class $$SeriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SeriesTable> {
  $$SeriesTableOrderingComposer({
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

  ColumnOrderings<String> get idFournisseur => $composableBuilder(
    column: $table.idFournisseur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idXtream => $composableBuilder(
    column: $table.idXtream,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get affiche => $composableBuilder(
    column: $table.affiche,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fond => $composableBuilder(
    column: $table.fond,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorie => $composableBuilder(
    column: $table.categorie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get casting => $composableBuilder(
    column: $table.casting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get annee => $composableBuilder(
    column: $table.annee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ajouteLe => $composableBuilder(
    column: $table.ajouteLe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detailsMajLe => $composableBuilder(
    column: $table.detailsMajLe,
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

class $$SeriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeriesTable> {
  $$SeriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idFournisseur => $composableBuilder(
    column: $table.idFournisseur,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idXtream =>
      $composableBuilder(column: $table.idXtream, builder: (column) => column);

  GeneratedColumn<String> get titre =>
      $composableBuilder(column: $table.titre, builder: (column) => column);

  GeneratedColumn<String> get titreNormalise => $composableBuilder(
    column: $table.titreNormalise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get affiche =>
      $composableBuilder(column: $table.affiche, builder: (column) => column);

  GeneratedColumn<String> get fond =>
      $composableBuilder(column: $table.fond, builder: (column) => column);

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<String> get synopsis =>
      $composableBuilder(column: $table.synopsis, builder: (column) => column);

  GeneratedColumn<String> get casting =>
      $composableBuilder(column: $table.casting, builder: (column) => column);

  GeneratedColumn<int> get annee =>
      $composableBuilder(column: $table.annee, builder: (column) => column);

  GeneratedColumn<double> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<DateTime> get ajouteLe =>
      $composableBuilder(column: $table.ajouteLe, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get detailsMajLe => $composableBuilder(
    column: $table.detailsMajLe,
    builder: (column) => column,
  );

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

class $$SeriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeriesTable,
          SeriesRow,
          $$SeriesTableFilterComposer,
          $$SeriesTableOrderingComposer,
          $$SeriesTableAnnotationComposer,
          $$SeriesTableCreateCompanionBuilder,
          $$SeriesTableUpdateCompanionBuilder,
          (SeriesRow, $$SeriesTableReferences),
          SeriesRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$SeriesTableTableManager(_$AppDatabase db, $SeriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<String> idFournisseur = const Value.absent(),
                Value<String?> idXtream = const Value.absent(),
                Value<String> titre = const Value.absent(),
                Value<String> titreNormalise = const Value.absent(),
                Value<String?> affiche = const Value.absent(),
                Value<String?> fond = const Value.absent(),
                Value<String?> categorie = const Value.absent(),
                Value<String?> synopsis = const Value.absent(),
                Value<String?> casting = const Value.absent(),
                Value<int?> annee = const Value.absent(),
                Value<double?> note = const Value.absent(),
                Value<String?> genres = const Value.absent(),
                Value<DateTime?> ajouteLe = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime?> detailsMajLe = const Value.absent(),
              }) => SeriesCompanion(
                id: id,
                sourceId: sourceId,
                idFournisseur: idFournisseur,
                idXtream: idXtream,
                titre: titre,
                titreNormalise: titreNormalise,
                affiche: affiche,
                fond: fond,
                categorie: categorie,
                synopsis: synopsis,
                casting: casting,
                annee: annee,
                note: note,
                genres: genres,
                ajouteLe: ajouteLe,
                position: position,
                detailsMajLe: detailsMajLe,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sourceId,
                required String idFournisseur,
                Value<String?> idXtream = const Value.absent(),
                required String titre,
                required String titreNormalise,
                Value<String?> affiche = const Value.absent(),
                Value<String?> fond = const Value.absent(),
                Value<String?> categorie = const Value.absent(),
                Value<String?> synopsis = const Value.absent(),
                Value<String?> casting = const Value.absent(),
                Value<int?> annee = const Value.absent(),
                Value<double?> note = const Value.absent(),
                Value<String?> genres = const Value.absent(),
                Value<DateTime?> ajouteLe = const Value.absent(),
                required int position,
                Value<DateTime?> detailsMajLe = const Value.absent(),
              }) => SeriesCompanion.insert(
                id: id,
                sourceId: sourceId,
                idFournisseur: idFournisseur,
                idXtream: idXtream,
                titre: titre,
                titreNormalise: titreNormalise,
                affiche: affiche,
                fond: fond,
                categorie: categorie,
                synopsis: synopsis,
                casting: casting,
                annee: annee,
                note: note,
                genres: genres,
                ajouteLe: ajouteLe,
                position: position,
                detailsMajLe: detailsMajLe,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeriesTable, SeriesRow>(table),
                  $$SeriesTableReferences(db, table, e),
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
                        referencedTable: $$SeriesTableReferences._sourceIdTable(
                          db,
                        ),
                        referencedColumn: $$SeriesTableReferences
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

typedef $$SeriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeriesTable,
      SeriesRow,
      $$SeriesTableFilterComposer,
      $$SeriesTableOrderingComposer,
      $$SeriesTableAnnotationComposer,
      $$SeriesTableCreateCompanionBuilder,
      $$SeriesTableUpdateCompanionBuilder,
      (SeriesRow, $$SeriesTableReferences),
      SeriesRow,
      PrefetchHooks Function({bool sourceId})
    >;
typedef $$PlaybackProgressTableCreateCompanionBuilder =
    PlaybackProgressCompanion Function({
      required int sourceId,
      required String streamUrl,
      required int positionS,
      Value<int?> dureeS,
      Value<bool> vu,
      required DateTime majLe,
      Value<int> rowid,
    });
typedef $$PlaybackProgressTableUpdateCompanionBuilder =
    PlaybackProgressCompanion Function({
      Value<int> sourceId,
      Value<String> streamUrl,
      Value<int> positionS,
      Value<int?> dureeS,
      Value<bool> vu,
      Value<DateTime> majLe,
      Value<int> rowid,
    });

final class $$PlaybackProgressTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PlaybackProgressTable,
          PlaybackProgressRow
        > {
  $$PlaybackProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('playback_progress__source_id__sources__id');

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

class $$PlaybackProgressTableFilterComposer
    extends Composer<_$AppDatabase, $PlaybackProgressTable> {
  $$PlaybackProgressTableFilterComposer({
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

  ColumnFilters<int> get positionS => $composableBuilder(
    column: $table.positionS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dureeS => $composableBuilder(
    column: $table.dureeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vu => $composableBuilder(
    column: $table.vu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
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

class $$PlaybackProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaybackProgressTable> {
  $$PlaybackProgressTableOrderingComposer({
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

  ColumnOrderings<int> get positionS => $composableBuilder(
    column: $table.positionS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dureeS => $composableBuilder(
    column: $table.dureeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vu => $composableBuilder(
    column: $table.vu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get majLe => $composableBuilder(
    column: $table.majLe,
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

class $$PlaybackProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaybackProgressTable> {
  $$PlaybackProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get streamUrl =>
      $composableBuilder(column: $table.streamUrl, builder: (column) => column);

  GeneratedColumn<int> get positionS =>
      $composableBuilder(column: $table.positionS, builder: (column) => column);

  GeneratedColumn<int> get dureeS =>
      $composableBuilder(column: $table.dureeS, builder: (column) => column);

  GeneratedColumn<bool> get vu =>
      $composableBuilder(column: $table.vu, builder: (column) => column);

  GeneratedColumn<DateTime> get majLe =>
      $composableBuilder(column: $table.majLe, builder: (column) => column);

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

class $$PlaybackProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaybackProgressTable,
          PlaybackProgressRow,
          $$PlaybackProgressTableFilterComposer,
          $$PlaybackProgressTableOrderingComposer,
          $$PlaybackProgressTableAnnotationComposer,
          $$PlaybackProgressTableCreateCompanionBuilder,
          $$PlaybackProgressTableUpdateCompanionBuilder,
          (PlaybackProgressRow, $$PlaybackProgressTableReferences),
          PlaybackProgressRow,
          PrefetchHooks Function({bool sourceId})
        > {
  $$PlaybackProgressTableTableManager(
    _$AppDatabase db,
    $PlaybackProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaybackProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaybackProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaybackProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sourceId = const Value.absent(),
                Value<String> streamUrl = const Value.absent(),
                Value<int> positionS = const Value.absent(),
                Value<int?> dureeS = const Value.absent(),
                Value<bool> vu = const Value.absent(),
                Value<DateTime> majLe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackProgressCompanion(
                sourceId: sourceId,
                streamUrl: streamUrl,
                positionS: positionS,
                dureeS: dureeS,
                vu: vu,
                majLe: majLe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int sourceId,
                required String streamUrl,
                required int positionS,
                Value<int?> dureeS = const Value.absent(),
                Value<bool> vu = const Value.absent(),
                required DateTime majLe,
                Value<int> rowid = const Value.absent(),
              }) => PlaybackProgressCompanion.insert(
                sourceId: sourceId,
                streamUrl: streamUrl,
                positionS: positionS,
                dureeS: dureeS,
                vu: vu,
                majLe: majLe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaybackProgressTable, PlaybackProgressRow>(
                    table,
                  ),
                  $$PlaybackProgressTableReferences(db, table, e),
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
                        referencedTable: $$PlaybackProgressTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$PlaybackProgressTableReferences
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

typedef $$PlaybackProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaybackProgressTable,
      PlaybackProgressRow,
      $$PlaybackProgressTableFilterComposer,
      $$PlaybackProgressTableOrderingComposer,
      $$PlaybackProgressTableAnnotationComposer,
      $$PlaybackProgressTableCreateCompanionBuilder,
      $$PlaybackProgressTableUpdateCompanionBuilder,
      (PlaybackProgressRow, $$PlaybackProgressTableReferences),
      PlaybackProgressRow,
      PrefetchHooks Function({bool sourceId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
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
  $$EpgChannelsTableTableManager get epgChannels =>
      $$EpgChannelsTableTableManager(_db, _db.epgChannels);
  $$ProgrammesTableTableManager get programmes =>
      $$ProgrammesTableTableManager(_db, _db.programmes);
  $$VodItemsTableTableManager get vodItems =>
      $$VodItemsTableTableManager(_db, _db.vodItems);
  $$VodDetailsTableTableManager get vodDetails =>
      $$VodDetailsTableTableManager(_db, _db.vodDetails);
  $$SeriesTableTableManager get series =>
      $$SeriesTableTableManager(_db, _db.series);
  $$PlaybackProgressTableTableManager get playbackProgress =>
      $$PlaybackProgressTableTableManager(_db, _db.playbackProgress);
}
