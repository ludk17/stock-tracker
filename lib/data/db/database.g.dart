// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AssetLogosTable extends AssetLogos
    with TableInfo<$AssetLogosTable, AssetLogoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetLogosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onDarkMeta = const VerificationMeta('onDark');
  @override
  late final GeneratedColumn<bool> onDark = GeneratedColumn<bool>(
    'on_dark',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("on_dark" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, bytes, onDark, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_logos';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetLogoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    }
    if (data.containsKey('on_dark')) {
      context.handle(
        _onDarkMeta,
        onDark.isAcceptableOrUnknown(data['on_dark']!, _onDarkMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AssetLogoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetLogoRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      ),
      onDark: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}on_dark'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $AssetLogosTable createAlias(String alias) {
    return $AssetLogosTable(attachedDatabase, alias);
  }
}

class AssetLogoRow extends DataClass implements Insertable<AssetLogoRow> {
  final String key;
  final Uint8List? bytes;

  /// Light logo on a transparent background: shown on a dark disc.
  final bool onDark;
  final DateTime fetchedAt;
  const AssetLogoRow({
    required this.key,
    this.bytes,
    required this.onDark,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || bytes != null) {
      map['bytes'] = Variable<Uint8List>(bytes);
    }
    map['on_dark'] = Variable<bool>(onDark);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  AssetLogosCompanion toCompanion(bool nullToAbsent) {
    return AssetLogosCompanion(
      key: Value(key),
      bytes: bytes == null && nullToAbsent
          ? const Value.absent()
          : Value(bytes),
      onDark: Value(onDark),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory AssetLogoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetLogoRow(
      key: serializer.fromJson<String>(json['key']),
      bytes: serializer.fromJson<Uint8List?>(json['bytes']),
      onDark: serializer.fromJson<bool>(json['onDark']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'bytes': serializer.toJson<Uint8List?>(bytes),
      'onDark': serializer.toJson<bool>(onDark),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  AssetLogoRow copyWith({
    String? key,
    Value<Uint8List?> bytes = const Value.absent(),
    bool? onDark,
    DateTime? fetchedAt,
  }) => AssetLogoRow(
    key: key ?? this.key,
    bytes: bytes.present ? bytes.value : this.bytes,
    onDark: onDark ?? this.onDark,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  AssetLogoRow copyWithCompanion(AssetLogosCompanion data) {
    return AssetLogoRow(
      key: data.key.present ? data.key.value : this.key,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      onDark: data.onDark.present ? data.onDark.value : this.onDark,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetLogoRow(')
          ..write('key: $key, ')
          ..write('bytes: $bytes, ')
          ..write('onDark: $onDark, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(key, $driftBlobEquality.hash(bytes), onDark, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetLogoRow &&
          other.key == this.key &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.onDark == this.onDark &&
          other.fetchedAt == this.fetchedAt);
}

class AssetLogosCompanion extends UpdateCompanion<AssetLogoRow> {
  final Value<String> key;
  final Value<Uint8List?> bytes;
  final Value<bool> onDark;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const AssetLogosCompanion({
    this.key = const Value.absent(),
    this.bytes = const Value.absent(),
    this.onDark = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetLogosCompanion.insert({
    required String key,
    this.bytes = const Value.absent(),
    this.onDark = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       fetchedAt = Value(fetchedAt);
  static Insertable<AssetLogoRow> custom({
    Expression<String>? key,
    Expression<Uint8List>? bytes,
    Expression<bool>? onDark,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (bytes != null) 'bytes': bytes,
      if (onDark != null) 'on_dark': onDark,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetLogosCompanion copyWith({
    Value<String>? key,
    Value<Uint8List?>? bytes,
    Value<bool>? onDark,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return AssetLogosCompanion(
      key: key ?? this.key,
      bytes: bytes ?? this.bytes,
      onDark: onDark ?? this.onDark,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (onDark.present) {
      map['on_dark'] = Variable<bool>(onDark.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetLogosCompanion(')
          ..write('key: $key, ')
          ..write('bytes: $bytes, ')
          ..write('onDark: $onDark, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PortfoliosTable extends Portfolios
    with TableInfo<$PortfoliosTable, PortfolioRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortfoliosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, archivedAt, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolios';
  @override
  VerificationContext validateIntegrity(
    Insertable<PortfolioRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PortfoliosTable createAlias(String alias) {
    return $PortfoliosTable(attachedDatabase, alias);
  }
}

class PortfolioRow extends DataClass implements Insertable<PortfolioRow> {
  final int id;
  final String name;
  final DateTime? archivedAt;
  final DateTime createdAt;
  const PortfolioRow({
    required this.id,
    required this.name,
    this.archivedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PortfoliosCompanion toCompanion(bool nullToAbsent) {
    return PortfoliosCompanion(
      id: Value(id),
      name: Value(name),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      createdAt: Value(createdAt),
    );
  }

  factory PortfolioRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PortfolioRow copyWith({
    int? id,
    String? name,
    Value<DateTime?> archivedAt = const Value.absent(),
    DateTime? createdAt,
  }) => PortfolioRow(
    id: id ?? this.id,
    name: name ?? this.name,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PortfolioRow copyWithCompanion(PortfoliosCompanion data) {
    return PortfolioRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, archivedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.archivedAt == this.archivedAt &&
          other.createdAt == this.createdAt);
}

class PortfoliosCompanion extends UpdateCompanion<PortfolioRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime?> archivedAt;
  final Value<DateTime> createdAt;
  const PortfoliosCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PortfoliosCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.archivedAt = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<PortfolioRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PortfoliosCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime?>? archivedAt,
    Value<DateTime>? createdAt,
  }) {
    return PortfoliosCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      archivedAt: archivedAt ?? this.archivedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortfoliosCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, AssetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<Market, String> market =
      GeneratedColumn<String>(
        'market',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Market>($AssetsTable.$convertermarket);
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AssetKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AssetKind>($AssetsTable.$converterkind);
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerRefMeta = const VerificationMeta(
    'providerRef',
  );
  @override
  late final GeneratedColumn<String> providerRef = GeneratedColumn<String>(
    'provider_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isManualMeta = const VerificationMeta(
    'isManual',
  );
  @override
  late final GeneratedColumn<bool> isManual = GeneratedColumn<bool>(
    'is_manual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_manual" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    market,
    symbol,
    name,
    kind,
    currency,
    providerRef,
    isManual,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('provider_ref')) {
      context.handle(
        _providerRefMeta,
        providerRef.isAcceptableOrUnknown(
          data['provider_ref']!,
          _providerRefMeta,
        ),
      );
    }
    if (data.containsKey('is_manual')) {
      context.handle(
        _isManualMeta,
        isManual.isAcceptableOrUnknown(data['is_manual']!, _isManualMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {market, symbol},
  ];
  @override
  AssetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      market: $AssetsTable.$convertermarket.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}market'],
        )!,
      ),
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $AssetsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      providerRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_ref'],
      ),
      isManual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_manual'],
      )!,
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Market, String, String> $convertermarket =
      const EnumNameConverter<Market>(Market.values);
  static JsonTypeConverter2<AssetKind, String, String> $converterkind =
      const EnumNameConverter<AssetKind>(AssetKind.values);
}

class AssetRow extends DataClass implements Insertable<AssetRow> {
  final int id;
  final Market market;
  final String symbol;
  final String name;
  final AssetKind kind;
  final String currency;
  final String? providerRef;
  final bool isManual;
  const AssetRow({
    required this.id,
    required this.market,
    required this.symbol,
    required this.name,
    required this.kind,
    required this.currency,
    this.providerRef,
    required this.isManual,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['market'] = Variable<String>(
        $AssetsTable.$convertermarket.toSql(market),
      );
    }
    map['symbol'] = Variable<String>(symbol);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>($AssetsTable.$converterkind.toSql(kind));
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || providerRef != null) {
      map['provider_ref'] = Variable<String>(providerRef);
    }
    map['is_manual'] = Variable<bool>(isManual);
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      market: Value(market),
      symbol: Value(symbol),
      name: Value(name),
      kind: Value(kind),
      currency: Value(currency),
      providerRef: providerRef == null && nullToAbsent
          ? const Value.absent()
          : Value(providerRef),
      isManual: Value(isManual),
    );
  }

  factory AssetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetRow(
      id: serializer.fromJson<int>(json['id']),
      market: $AssetsTable.$convertermarket.fromJson(
        serializer.fromJson<String>(json['market']),
      ),
      symbol: serializer.fromJson<String>(json['symbol']),
      name: serializer.fromJson<String>(json['name']),
      kind: $AssetsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      currency: serializer.fromJson<String>(json['currency']),
      providerRef: serializer.fromJson<String?>(json['providerRef']),
      isManual: serializer.fromJson<bool>(json['isManual']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'market': serializer.toJson<String>(
        $AssetsTable.$convertermarket.toJson(market),
      ),
      'symbol': serializer.toJson<String>(symbol),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $AssetsTable.$converterkind.toJson(kind),
      ),
      'currency': serializer.toJson<String>(currency),
      'providerRef': serializer.toJson<String?>(providerRef),
      'isManual': serializer.toJson<bool>(isManual),
    };
  }

  AssetRow copyWith({
    int? id,
    Market? market,
    String? symbol,
    String? name,
    AssetKind? kind,
    String? currency,
    Value<String?> providerRef = const Value.absent(),
    bool? isManual,
  }) => AssetRow(
    id: id ?? this.id,
    market: market ?? this.market,
    symbol: symbol ?? this.symbol,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    currency: currency ?? this.currency,
    providerRef: providerRef.present ? providerRef.value : this.providerRef,
    isManual: isManual ?? this.isManual,
  );
  AssetRow copyWithCompanion(AssetsCompanion data) {
    return AssetRow(
      id: data.id.present ? data.id.value : this.id,
      market: data.market.present ? data.market.value : this.market,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      currency: data.currency.present ? data.currency.value : this.currency,
      providerRef: data.providerRef.present
          ? data.providerRef.value
          : this.providerRef,
      isManual: data.isManual.present ? data.isManual.value : this.isManual,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetRow(')
          ..write('id: $id, ')
          ..write('market: $market, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('providerRef: $providerRef, ')
          ..write('isManual: $isManual')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    market,
    symbol,
    name,
    kind,
    currency,
    providerRef,
    isManual,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetRow &&
          other.id == this.id &&
          other.market == this.market &&
          other.symbol == this.symbol &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.currency == this.currency &&
          other.providerRef == this.providerRef &&
          other.isManual == this.isManual);
}

class AssetsCompanion extends UpdateCompanion<AssetRow> {
  final Value<int> id;
  final Value<Market> market;
  final Value<String> symbol;
  final Value<String> name;
  final Value<AssetKind> kind;
  final Value<String> currency;
  final Value<String?> providerRef;
  final Value<bool> isManual;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.market = const Value.absent(),
    this.symbol = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.currency = const Value.absent(),
    this.providerRef = const Value.absent(),
    this.isManual = const Value.absent(),
  });
  AssetsCompanion.insert({
    this.id = const Value.absent(),
    required Market market,
    required String symbol,
    required String name,
    required AssetKind kind,
    required String currency,
    this.providerRef = const Value.absent(),
    this.isManual = const Value.absent(),
  }) : market = Value(market),
       symbol = Value(symbol),
       name = Value(name),
       kind = Value(kind),
       currency = Value(currency);
  static Insertable<AssetRow> custom({
    Expression<int>? id,
    Expression<String>? market,
    Expression<String>? symbol,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? currency,
    Expression<String>? providerRef,
    Expression<bool>? isManual,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (market != null) 'market': market,
      if (symbol != null) 'symbol': symbol,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (currency != null) 'currency': currency,
      if (providerRef != null) 'provider_ref': providerRef,
      if (isManual != null) 'is_manual': isManual,
    });
  }

  AssetsCompanion copyWith({
    Value<int>? id,
    Value<Market>? market,
    Value<String>? symbol,
    Value<String>? name,
    Value<AssetKind>? kind,
    Value<String>? currency,
    Value<String?>? providerRef,
    Value<bool>? isManual,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      market: market ?? this.market,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
      providerRef: providerRef ?? this.providerRef,
      isManual: isManual ?? this.isManual,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (market.present) {
      map['market'] = Variable<String>(
        $AssetsTable.$convertermarket.toSql(market.value),
      );
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AssetsTable.$converterkind.toSql(kind.value),
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (providerRef.present) {
      map['provider_ref'] = Variable<String>(providerRef.value);
    }
    if (isManual.present) {
      map['is_manual'] = Variable<bool>(isManual.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('market: $market, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('providerRef: $providerRef, ')
          ..write('isManual: $isManual')
          ..write(')'))
        .toString();
  }
}

class $MovementsTable extends Movements
    with TableInfo<$MovementsTable, MovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _portfolioIdMeta = const VerificationMeta(
    'portfolioId',
  );
  @override
  late final GeneratedColumn<int> portfolioId = GeneratedColumn<int>(
    'portfolio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES portfolios (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MovementKind, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MovementKind>($MovementsTable.$convertertype);
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> quantity =
      GeneratedColumn<String>(
        'quantity',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Decimal?>($MovementsTable.$converterquantityn);
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> unitPrice =
      GeneratedColumn<String>(
        'unit_price',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Decimal?>($MovementsTable.$converterunitPricen);
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> fee =
      GeneratedColumn<String>(
        'fee',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Decimal>($MovementsTable.$converterfee);
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> amount =
      GeneratedColumn<String>(
        'amount',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Decimal?>($MovementsTable.$converteramountn);
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> taxWithheld =
      GeneratedColumn<String>(
        'tax_withheld',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Decimal?>($MovementsTable.$convertertaxWithheldn);
  static const VerificationMeta _counterCurrencyMeta = const VerificationMeta(
    'counterCurrency',
  );
  @override
  late final GeneratedColumn<String> counterCurrency = GeneratedColumn<String>(
    'counter_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> counterAmount =
      GeneratedColumn<String>(
        'counter_amount',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Decimal?>($MovementsTable.$convertercounterAmountn);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    portfolioId,
    type,
    occurredAt,
    assetId,
    quantity,
    unitPrice,
    fee,
    currency,
    amount,
    taxWithheld,
    counterCurrency,
    counterAmount,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<MovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('portfolio_id')) {
      context.handle(
        _portfolioIdMeta,
        portfolioId.isAcceptableOrUnknown(
          data['portfolio_id']!,
          _portfolioIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_portfolioIdMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('counter_currency')) {
      context.handle(
        _counterCurrencyMeta,
        counterCurrency.isAcceptableOrUnknown(
          data['counter_currency']!,
          _counterCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      portfolioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}portfolio_id'],
      )!,
      type: $MovementsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      ),
      quantity: $MovementsTable.$converterquantityn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}quantity'],
        ),
      ),
      unitPrice: $MovementsTable.$converterunitPricen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit_price'],
        ),
      ),
      fee: $MovementsTable.$converterfee.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fee'],
        )!,
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      amount: $MovementsTable.$converteramountn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}amount'],
        ),
      ),
      taxWithheld: $MovementsTable.$convertertaxWithheldn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tax_withheld'],
        ),
      ),
      counterCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counter_currency'],
      ),
      counterAmount: $MovementsTable.$convertercounterAmountn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}counter_amount'],
        ),
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MovementsTable createAlias(String alias) {
    return $MovementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MovementKind, String, String> $convertertype =
      const EnumNameConverter<MovementKind>(MovementKind.values);
  static TypeConverter<Decimal, String> $converterquantity =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converterquantityn =
      NullAwareTypeConverter.wrap($converterquantity);
  static TypeConverter<Decimal, String> $converterunitPrice =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converterunitPricen =
      NullAwareTypeConverter.wrap($converterunitPrice);
  static TypeConverter<Decimal, String> $converterfee =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converteramountn =
      NullAwareTypeConverter.wrap($converteramount);
  static TypeConverter<Decimal, String> $convertertaxWithheld =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $convertertaxWithheldn =
      NullAwareTypeConverter.wrap($convertertaxWithheld);
  static TypeConverter<Decimal, String> $convertercounterAmount =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $convertercounterAmountn =
      NullAwareTypeConverter.wrap($convertercounterAmount);
}

class MovementRow extends DataClass implements Insertable<MovementRow> {
  final int id;
  final int portfolioId;
  final MovementKind type;
  final DateTime occurredAt;
  final int? assetId;
  final Decimal? quantity;
  final Decimal? unitPrice;
  final Decimal fee;
  final String currency;

  /// Deposit, withdrawal, dividend (net) or the amount an exchange takes out.
  final Decimal? amount;
  final Decimal? taxWithheld;
  final String? counterCurrency;
  final Decimal? counterAmount;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MovementRow({
    required this.id,
    required this.portfolioId,
    required this.type,
    required this.occurredAt,
    this.assetId,
    this.quantity,
    this.unitPrice,
    required this.fee,
    required this.currency,
    this.amount,
    this.taxWithheld,
    this.counterCurrency,
    this.counterAmount,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['portfolio_id'] = Variable<int>(portfolioId);
    {
      map['type'] = Variable<String>(
        $MovementsTable.$convertertype.toSql(type),
      );
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    if (!nullToAbsent || assetId != null) {
      map['asset_id'] = Variable<int>(assetId);
    }
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<String>(
        $MovementsTable.$converterquantityn.toSql(quantity),
      );
    }
    if (!nullToAbsent || unitPrice != null) {
      map['unit_price'] = Variable<String>(
        $MovementsTable.$converterunitPricen.toSql(unitPrice),
      );
    }
    {
      map['fee'] = Variable<String>($MovementsTable.$converterfee.toSql(fee));
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<String>(
        $MovementsTable.$converteramountn.toSql(amount),
      );
    }
    if (!nullToAbsent || taxWithheld != null) {
      map['tax_withheld'] = Variable<String>(
        $MovementsTable.$convertertaxWithheldn.toSql(taxWithheld),
      );
    }
    if (!nullToAbsent || counterCurrency != null) {
      map['counter_currency'] = Variable<String>(counterCurrency);
    }
    if (!nullToAbsent || counterAmount != null) {
      map['counter_amount'] = Variable<String>(
        $MovementsTable.$convertercounterAmountn.toSql(counterAmount),
      );
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MovementsCompanion toCompanion(bool nullToAbsent) {
    return MovementsCompanion(
      id: Value(id),
      portfolioId: Value(portfolioId),
      type: Value(type),
      occurredAt: Value(occurredAt),
      assetId: assetId == null && nullToAbsent
          ? const Value.absent()
          : Value(assetId),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      unitPrice: unitPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPrice),
      fee: Value(fee),
      currency: Value(currency),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      taxWithheld: taxWithheld == null && nullToAbsent
          ? const Value.absent()
          : Value(taxWithheld),
      counterCurrency: counterCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(counterCurrency),
      counterAmount: counterAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(counterAmount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovementRow(
      id: serializer.fromJson<int>(json['id']),
      portfolioId: serializer.fromJson<int>(json['portfolioId']),
      type: $MovementsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      assetId: serializer.fromJson<int?>(json['assetId']),
      quantity: serializer.fromJson<Decimal?>(json['quantity']),
      unitPrice: serializer.fromJson<Decimal?>(json['unitPrice']),
      fee: serializer.fromJson<Decimal>(json['fee']),
      currency: serializer.fromJson<String>(json['currency']),
      amount: serializer.fromJson<Decimal?>(json['amount']),
      taxWithheld: serializer.fromJson<Decimal?>(json['taxWithheld']),
      counterCurrency: serializer.fromJson<String?>(json['counterCurrency']),
      counterAmount: serializer.fromJson<Decimal?>(json['counterAmount']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'portfolioId': serializer.toJson<int>(portfolioId),
      'type': serializer.toJson<String>(
        $MovementsTable.$convertertype.toJson(type),
      ),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'assetId': serializer.toJson<int?>(assetId),
      'quantity': serializer.toJson<Decimal?>(quantity),
      'unitPrice': serializer.toJson<Decimal?>(unitPrice),
      'fee': serializer.toJson<Decimal>(fee),
      'currency': serializer.toJson<String>(currency),
      'amount': serializer.toJson<Decimal?>(amount),
      'taxWithheld': serializer.toJson<Decimal?>(taxWithheld),
      'counterCurrency': serializer.toJson<String?>(counterCurrency),
      'counterAmount': serializer.toJson<Decimal?>(counterAmount),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MovementRow copyWith({
    int? id,
    int? portfolioId,
    MovementKind? type,
    DateTime? occurredAt,
    Value<int?> assetId = const Value.absent(),
    Value<Decimal?> quantity = const Value.absent(),
    Value<Decimal?> unitPrice = const Value.absent(),
    Decimal? fee,
    String? currency,
    Value<Decimal?> amount = const Value.absent(),
    Value<Decimal?> taxWithheld = const Value.absent(),
    Value<String?> counterCurrency = const Value.absent(),
    Value<Decimal?> counterAmount = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MovementRow(
    id: id ?? this.id,
    portfolioId: portfolioId ?? this.portfolioId,
    type: type ?? this.type,
    occurredAt: occurredAt ?? this.occurredAt,
    assetId: assetId.present ? assetId.value : this.assetId,
    quantity: quantity.present ? quantity.value : this.quantity,
    unitPrice: unitPrice.present ? unitPrice.value : this.unitPrice,
    fee: fee ?? this.fee,
    currency: currency ?? this.currency,
    amount: amount.present ? amount.value : this.amount,
    taxWithheld: taxWithheld.present ? taxWithheld.value : this.taxWithheld,
    counterCurrency: counterCurrency.present
        ? counterCurrency.value
        : this.counterCurrency,
    counterAmount: counterAmount.present
        ? counterAmount.value
        : this.counterAmount,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MovementRow copyWithCompanion(MovementsCompanion data) {
    return MovementRow(
      id: data.id.present ? data.id.value : this.id,
      portfolioId: data.portfolioId.present
          ? data.portfolioId.value
          : this.portfolioId,
      type: data.type.present ? data.type.value : this.type,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      fee: data.fee.present ? data.fee.value : this.fee,
      currency: data.currency.present ? data.currency.value : this.currency,
      amount: data.amount.present ? data.amount.value : this.amount,
      taxWithheld: data.taxWithheld.present
          ? data.taxWithheld.value
          : this.taxWithheld,
      counterCurrency: data.counterCurrency.present
          ? data.counterCurrency.value
          : this.counterCurrency,
      counterAmount: data.counterAmount.present
          ? data.counterAmount.value
          : this.counterAmount,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MovementRow(')
          ..write('id: $id, ')
          ..write('portfolioId: $portfolioId, ')
          ..write('type: $type, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('assetId: $assetId, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('amount: $amount, ')
          ..write('taxWithheld: $taxWithheld, ')
          ..write('counterCurrency: $counterCurrency, ')
          ..write('counterAmount: $counterAmount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    portfolioId,
    type,
    occurredAt,
    assetId,
    quantity,
    unitPrice,
    fee,
    currency,
    amount,
    taxWithheld,
    counterCurrency,
    counterAmount,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovementRow &&
          other.id == this.id &&
          other.portfolioId == this.portfolioId &&
          other.type == this.type &&
          other.occurredAt == this.occurredAt &&
          other.assetId == this.assetId &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice &&
          other.fee == this.fee &&
          other.currency == this.currency &&
          other.amount == this.amount &&
          other.taxWithheld == this.taxWithheld &&
          other.counterCurrency == this.counterCurrency &&
          other.counterAmount == this.counterAmount &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MovementsCompanion extends UpdateCompanion<MovementRow> {
  final Value<int> id;
  final Value<int> portfolioId;
  final Value<MovementKind> type;
  final Value<DateTime> occurredAt;
  final Value<int?> assetId;
  final Value<Decimal?> quantity;
  final Value<Decimal?> unitPrice;
  final Value<Decimal> fee;
  final Value<String> currency;
  final Value<Decimal?> amount;
  final Value<Decimal?> taxWithheld;
  final Value<String?> counterCurrency;
  final Value<Decimal?> counterAmount;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MovementsCompanion({
    this.id = const Value.absent(),
    this.portfolioId = const Value.absent(),
    this.type = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.assetId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.fee = const Value.absent(),
    this.currency = const Value.absent(),
    this.amount = const Value.absent(),
    this.taxWithheld = const Value.absent(),
    this.counterCurrency = const Value.absent(),
    this.counterAmount = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MovementsCompanion.insert({
    this.id = const Value.absent(),
    required int portfolioId,
    required MovementKind type,
    required DateTime occurredAt,
    this.assetId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    required Decimal fee,
    required String currency,
    this.amount = const Value.absent(),
    this.taxWithheld = const Value.absent(),
    this.counterCurrency = const Value.absent(),
    this.counterAmount = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : portfolioId = Value(portfolioId),
       type = Value(type),
       occurredAt = Value(occurredAt),
       fee = Value(fee),
       currency = Value(currency),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MovementRow> custom({
    Expression<int>? id,
    Expression<int>? portfolioId,
    Expression<String>? type,
    Expression<DateTime>? occurredAt,
    Expression<int>? assetId,
    Expression<String>? quantity,
    Expression<String>? unitPrice,
    Expression<String>? fee,
    Expression<String>? currency,
    Expression<String>? amount,
    Expression<String>? taxWithheld,
    Expression<String>? counterCurrency,
    Expression<String>? counterAmount,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (portfolioId != null) 'portfolio_id': portfolioId,
      if (type != null) 'type': type,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (assetId != null) 'asset_id': assetId,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (fee != null) 'fee': fee,
      if (currency != null) 'currency': currency,
      if (amount != null) 'amount': amount,
      if (taxWithheld != null) 'tax_withheld': taxWithheld,
      if (counterCurrency != null) 'counter_currency': counterCurrency,
      if (counterAmount != null) 'counter_amount': counterAmount,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MovementsCompanion copyWith({
    Value<int>? id,
    Value<int>? portfolioId,
    Value<MovementKind>? type,
    Value<DateTime>? occurredAt,
    Value<int?>? assetId,
    Value<Decimal?>? quantity,
    Value<Decimal?>? unitPrice,
    Value<Decimal>? fee,
    Value<String>? currency,
    Value<Decimal?>? amount,
    Value<Decimal?>? taxWithheld,
    Value<String?>? counterCurrency,
    Value<Decimal?>? counterAmount,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MovementsCompanion(
      id: id ?? this.id,
      portfolioId: portfolioId ?? this.portfolioId,
      type: type ?? this.type,
      occurredAt: occurredAt ?? this.occurredAt,
      assetId: assetId ?? this.assetId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      fee: fee ?? this.fee,
      currency: currency ?? this.currency,
      amount: amount ?? this.amount,
      taxWithheld: taxWithheld ?? this.taxWithheld,
      counterCurrency: counterCurrency ?? this.counterCurrency,
      counterAmount: counterAmount ?? this.counterAmount,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (portfolioId.present) {
      map['portfolio_id'] = Variable<int>(portfolioId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $MovementsTable.$convertertype.toSql(type.value),
      );
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(
        $MovementsTable.$converterquantityn.toSql(quantity.value),
      );
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<String>(
        $MovementsTable.$converterunitPricen.toSql(unitPrice.value),
      );
    }
    if (fee.present) {
      map['fee'] = Variable<String>(
        $MovementsTable.$converterfee.toSql(fee.value),
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
        $MovementsTable.$converteramountn.toSql(amount.value),
      );
    }
    if (taxWithheld.present) {
      map['tax_withheld'] = Variable<String>(
        $MovementsTable.$convertertaxWithheldn.toSql(taxWithheld.value),
      );
    }
    if (counterCurrency.present) {
      map['counter_currency'] = Variable<String>(counterCurrency.value);
    }
    if (counterAmount.present) {
      map['counter_amount'] = Variable<String>(
        $MovementsTable.$convertercounterAmountn.toSql(counterAmount.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovementsCompanion(')
          ..write('id: $id, ')
          ..write('portfolioId: $portfolioId, ')
          ..write('type: $type, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('assetId: $assetId, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('fee: $fee, ')
          ..write('currency: $currency, ')
          ..write('amount: $amount, ')
          ..write('taxWithheld: $taxWithheld, ')
          ..write('counterCurrency: $counterCurrency, ')
          ..write('counterAmount: $counterAmount, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PriceQuotesTable extends PriceQuotes
    with TableInfo<$PriceQuotesTable, PriceQuoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceQuotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> price =
      GeneratedColumn<String>(
        'price',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Decimal>($PriceQuotesTable.$converterprice);
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> previousClose =
      GeneratedColumn<String>(
        'previous_close',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Decimal?>($PriceQuotesTable.$converterpreviousClosen);
  static const VerificationMeta _quotedAtMeta = const VerificationMeta(
    'quotedAt',
  );
  @override
  late final GeneratedColumn<DateTime> quotedAt = GeneratedColumn<DateTime>(
    'quoted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuoteSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<QuoteSource>($PriceQuotesTable.$convertersource);
  @override
  List<GeneratedColumn> get $columns => [
    assetId,
    price,
    previousClose,
    quotedAt,
    fetchedAt,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_quotes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceQuoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('quoted_at')) {
      context.handle(
        _quotedAtMeta,
        quotedAt.isAcceptableOrUnknown(data['quoted_at']!, _quotedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_quotedAtMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  PriceQuoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceQuoteRow(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
      price: $PriceQuotesTable.$converterprice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}price'],
        )!,
      ),
      previousClose: $PriceQuotesTable.$converterpreviousClosen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}previous_close'],
        ),
      ),
      quotedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}quoted_at'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      source: $PriceQuotesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
    );
  }

  @override
  $PriceQuotesTable createAlias(String alias) {
    return $PriceQuotesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterprice =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterpreviousClose =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converterpreviousClosen =
      NullAwareTypeConverter.wrap($converterpreviousClose);
  static JsonTypeConverter2<QuoteSource, String, String> $convertersource =
      const EnumNameConverter<QuoteSource>(QuoteSource.values);
}

class PriceQuoteRow extends DataClass implements Insertable<PriceQuoteRow> {
  final int assetId;
  final Decimal price;
  final Decimal? previousClose;
  final DateTime quotedAt;
  final DateTime fetchedAt;
  final QuoteSource source;
  const PriceQuoteRow({
    required this.assetId,
    required this.price,
    this.previousClose,
    required this.quotedAt,
    required this.fetchedAt,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    {
      map['price'] = Variable<String>(
        $PriceQuotesTable.$converterprice.toSql(price),
      );
    }
    if (!nullToAbsent || previousClose != null) {
      map['previous_close'] = Variable<String>(
        $PriceQuotesTable.$converterpreviousClosen.toSql(previousClose),
      );
    }
    map['quoted_at'] = Variable<DateTime>(quotedAt);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    {
      map['source'] = Variable<String>(
        $PriceQuotesTable.$convertersource.toSql(source),
      );
    }
    return map;
  }

  PriceQuotesCompanion toCompanion(bool nullToAbsent) {
    return PriceQuotesCompanion(
      assetId: Value(assetId),
      price: Value(price),
      previousClose: previousClose == null && nullToAbsent
          ? const Value.absent()
          : Value(previousClose),
      quotedAt: Value(quotedAt),
      fetchedAt: Value(fetchedAt),
      source: Value(source),
    );
  }

  factory PriceQuoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceQuoteRow(
      assetId: serializer.fromJson<int>(json['assetId']),
      price: serializer.fromJson<Decimal>(json['price']),
      previousClose: serializer.fromJson<Decimal?>(json['previousClose']),
      quotedAt: serializer.fromJson<DateTime>(json['quotedAt']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      source: $PriceQuotesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<int>(assetId),
      'price': serializer.toJson<Decimal>(price),
      'previousClose': serializer.toJson<Decimal?>(previousClose),
      'quotedAt': serializer.toJson<DateTime>(quotedAt),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'source': serializer.toJson<String>(
        $PriceQuotesTable.$convertersource.toJson(source),
      ),
    };
  }

  PriceQuoteRow copyWith({
    int? assetId,
    Decimal? price,
    Value<Decimal?> previousClose = const Value.absent(),
    DateTime? quotedAt,
    DateTime? fetchedAt,
    QuoteSource? source,
  }) => PriceQuoteRow(
    assetId: assetId ?? this.assetId,
    price: price ?? this.price,
    previousClose: previousClose.present
        ? previousClose.value
        : this.previousClose,
    quotedAt: quotedAt ?? this.quotedAt,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    source: source ?? this.source,
  );
  PriceQuoteRow copyWithCompanion(PriceQuotesCompanion data) {
    return PriceQuoteRow(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      price: data.price.present ? data.price.value : this.price,
      previousClose: data.previousClose.present
          ? data.previousClose.value
          : this.previousClose,
      quotedAt: data.quotedAt.present ? data.quotedAt.value : this.quotedAt,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceQuoteRow(')
          ..write('assetId: $assetId, ')
          ..write('price: $price, ')
          ..write('previousClose: $previousClose, ')
          ..write('quotedAt: $quotedAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(assetId, price, previousClose, quotedAt, fetchedAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceQuoteRow &&
          other.assetId == this.assetId &&
          other.price == this.price &&
          other.previousClose == this.previousClose &&
          other.quotedAt == this.quotedAt &&
          other.fetchedAt == this.fetchedAt &&
          other.source == this.source);
}

class PriceQuotesCompanion extends UpdateCompanion<PriceQuoteRow> {
  final Value<int> assetId;
  final Value<Decimal> price;
  final Value<Decimal?> previousClose;
  final Value<DateTime> quotedAt;
  final Value<DateTime> fetchedAt;
  final Value<QuoteSource> source;
  const PriceQuotesCompanion({
    this.assetId = const Value.absent(),
    this.price = const Value.absent(),
    this.previousClose = const Value.absent(),
    this.quotedAt = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.source = const Value.absent(),
  });
  PriceQuotesCompanion.insert({
    this.assetId = const Value.absent(),
    required Decimal price,
    this.previousClose = const Value.absent(),
    required DateTime quotedAt,
    required DateTime fetchedAt,
    required QuoteSource source,
  }) : price = Value(price),
       quotedAt = Value(quotedAt),
       fetchedAt = Value(fetchedAt),
       source = Value(source);
  static Insertable<PriceQuoteRow> custom({
    Expression<int>? assetId,
    Expression<String>? price,
    Expression<String>? previousClose,
    Expression<DateTime>? quotedAt,
    Expression<DateTime>? fetchedAt,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (price != null) 'price': price,
      if (previousClose != null) 'previous_close': previousClose,
      if (quotedAt != null) 'quoted_at': quotedAt,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (source != null) 'source': source,
    });
  }

  PriceQuotesCompanion copyWith({
    Value<int>? assetId,
    Value<Decimal>? price,
    Value<Decimal?>? previousClose,
    Value<DateTime>? quotedAt,
    Value<DateTime>? fetchedAt,
    Value<QuoteSource>? source,
  }) {
    return PriceQuotesCompanion(
      assetId: assetId ?? this.assetId,
      price: price ?? this.price,
      previousClose: previousClose ?? this.previousClose,
      quotedAt: quotedAt ?? this.quotedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(
        $PriceQuotesTable.$converterprice.toSql(price.value),
      );
    }
    if (previousClose.present) {
      map['previous_close'] = Variable<String>(
        $PriceQuotesTable.$converterpreviousClosen.toSql(previousClose.value),
      );
    }
    if (quotedAt.present) {
      map['quoted_at'] = Variable<DateTime>(quotedAt.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $PriceQuotesTable.$convertersource.toSql(source.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceQuotesCompanion(')
          ..write('assetId: $assetId, ')
          ..write('price: $price, ')
          ..write('previousClose: $previousClose, ')
          ..write('quotedAt: $quotedAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $PricePointsTable extends PricePoints
    with TableInfo<$PricePointsTable, PricePointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PricePointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id)',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> price =
      GeneratedColumn<String>(
        'price',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Decimal>($PricePointsTable.$converterprice);
  @override
  List<GeneratedColumn> get $columns => [assetId, at, price];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<PricePointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId, at};
  @override
  PricePointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PricePointRow(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      price: $PricePointsTable.$converterprice.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}price'],
        )!,
      ),
    );
  }

  @override
  $PricePointsTable createAlias(String alias) {
    return $PricePointsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterprice =
      const DecimalConverter();
}

class PricePointRow extends DataClass implements Insertable<PricePointRow> {
  final int assetId;
  final DateTime at;
  final Decimal price;
  const PricePointRow({
    required this.assetId,
    required this.at,
    required this.price,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    map['at'] = Variable<DateTime>(at);
    {
      map['price'] = Variable<String>(
        $PricePointsTable.$converterprice.toSql(price),
      );
    }
    return map;
  }

  PricePointsCompanion toCompanion(bool nullToAbsent) {
    return PricePointsCompanion(
      assetId: Value(assetId),
      at: Value(at),
      price: Value(price),
    );
  }

  factory PricePointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PricePointRow(
      assetId: serializer.fromJson<int>(json['assetId']),
      at: serializer.fromJson<DateTime>(json['at']),
      price: serializer.fromJson<Decimal>(json['price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<int>(assetId),
      'at': serializer.toJson<DateTime>(at),
      'price': serializer.toJson<Decimal>(price),
    };
  }

  PricePointRow copyWith({int? assetId, DateTime? at, Decimal? price}) =>
      PricePointRow(
        assetId: assetId ?? this.assetId,
        at: at ?? this.at,
        price: price ?? this.price,
      );
  PricePointRow copyWithCompanion(PricePointsCompanion data) {
    return PricePointRow(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      at: data.at.present ? data.at.value : this.at,
      price: data.price.present ? data.price.value : this.price,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PricePointRow(')
          ..write('assetId: $assetId, ')
          ..write('at: $at, ')
          ..write('price: $price')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, at, price);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PricePointRow &&
          other.assetId == this.assetId &&
          other.at == this.at &&
          other.price == this.price);
}

class PricePointsCompanion extends UpdateCompanion<PricePointRow> {
  final Value<int> assetId;
  final Value<DateTime> at;
  final Value<Decimal> price;
  final Value<int> rowid;
  const PricePointsCompanion({
    this.assetId = const Value.absent(),
    this.at = const Value.absent(),
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PricePointsCompanion.insert({
    required int assetId,
    required DateTime at,
    required Decimal price,
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       at = Value(at),
       price = Value(price);
  static Insertable<PricePointRow> custom({
    Expression<int>? assetId,
    Expression<DateTime>? at,
    Expression<String>? price,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (at != null) 'at': at,
      if (price != null) 'price': price,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PricePointsCompanion copyWith({
    Value<int>? assetId,
    Value<DateTime>? at,
    Value<Decimal>? price,
    Value<int>? rowid,
  }) {
    return PricePointsCompanion(
      assetId: assetId ?? this.assetId,
      at: at ?? this.at,
      price: price ?? this.price,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(
        $PricePointsTable.$converterprice.toSql(price.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PricePointsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('at: $at, ')
          ..write('price: $price, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FxRatesTable extends FxRates with TableInfo<$FxRatesTable, FxRateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FxRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quoteMeta = const VerificationMeta('quote');
  @override
  late final GeneratedColumn<String> quote = GeneratedColumn<String>(
    'quote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rateDateMeta = const VerificationMeta(
    'rateDate',
  );
  @override
  late final GeneratedColumn<DateTime> rateDate = GeneratedColumn<DateTime>(
    'rate_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> rate =
      GeneratedColumn<String>(
        'rate',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Decimal>($FxRatesTable.$converterrate);
  @override
  late final GeneratedColumnWithTypeConverter<FxSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FxSource>($FxRatesTable.$convertersource);
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    base,
    quote,
    rateDate,
    rate,
    source,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fx_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<FxRateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    } else if (isInserting) {
      context.missing(_baseMeta);
    }
    if (data.containsKey('quote')) {
      context.handle(
        _quoteMeta,
        quote.isAcceptableOrUnknown(data['quote']!, _quoteMeta),
      );
    } else if (isInserting) {
      context.missing(_quoteMeta);
    }
    if (data.containsKey('rate_date')) {
      context.handle(
        _rateDateMeta,
        rateDate.isAcceptableOrUnknown(data['rate_date']!, _rateDateMeta),
      );
    } else if (isInserting) {
      context.missing(_rateDateMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {base, quote, rateDate};
  @override
  FxRateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FxRateRow(
      base: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base'],
      )!,
      quote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote'],
      )!,
      rateDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rate_date'],
      )!,
      rate: $FxRatesTable.$converterrate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rate'],
        )!,
      ),
      source: $FxRatesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $FxRatesTable createAlias(String alias) {
    return $FxRatesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterrate =
      const DecimalConverter();
  static JsonTypeConverter2<FxSource, String, String> $convertersource =
      const EnumNameConverter<FxSource>(FxSource.values);
}

class FxRateRow extends DataClass implements Insertable<FxRateRow> {
  final String base;
  final String quote;
  final DateTime rateDate;
  final Decimal rate;
  final FxSource source;
  final DateTime fetchedAt;
  const FxRateRow({
    required this.base,
    required this.quote,
    required this.rateDate,
    required this.rate,
    required this.source,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['base'] = Variable<String>(base);
    map['quote'] = Variable<String>(quote);
    map['rate_date'] = Variable<DateTime>(rateDate);
    {
      map['rate'] = Variable<String>($FxRatesTable.$converterrate.toSql(rate));
    }
    {
      map['source'] = Variable<String>(
        $FxRatesTable.$convertersource.toSql(source),
      );
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  FxRatesCompanion toCompanion(bool nullToAbsent) {
    return FxRatesCompanion(
      base: Value(base),
      quote: Value(quote),
      rateDate: Value(rateDate),
      rate: Value(rate),
      source: Value(source),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory FxRateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FxRateRow(
      base: serializer.fromJson<String>(json['base']),
      quote: serializer.fromJson<String>(json['quote']),
      rateDate: serializer.fromJson<DateTime>(json['rateDate']),
      rate: serializer.fromJson<Decimal>(json['rate']),
      source: $FxRatesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'base': serializer.toJson<String>(base),
      'quote': serializer.toJson<String>(quote),
      'rateDate': serializer.toJson<DateTime>(rateDate),
      'rate': serializer.toJson<Decimal>(rate),
      'source': serializer.toJson<String>(
        $FxRatesTable.$convertersource.toJson(source),
      ),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  FxRateRow copyWith({
    String? base,
    String? quote,
    DateTime? rateDate,
    Decimal? rate,
    FxSource? source,
    DateTime? fetchedAt,
  }) => FxRateRow(
    base: base ?? this.base,
    quote: quote ?? this.quote,
    rateDate: rateDate ?? this.rateDate,
    rate: rate ?? this.rate,
    source: source ?? this.source,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  FxRateRow copyWithCompanion(FxRatesCompanion data) {
    return FxRateRow(
      base: data.base.present ? data.base.value : this.base,
      quote: data.quote.present ? data.quote.value : this.quote,
      rateDate: data.rateDate.present ? data.rateDate.value : this.rateDate,
      rate: data.rate.present ? data.rate.value : this.rate,
      source: data.source.present ? data.source.value : this.source,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FxRateRow(')
          ..write('base: $base, ')
          ..write('quote: $quote, ')
          ..write('rateDate: $rateDate, ')
          ..write('rate: $rate, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(base, quote, rateDate, rate, source, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FxRateRow &&
          other.base == this.base &&
          other.quote == this.quote &&
          other.rateDate == this.rateDate &&
          other.rate == this.rate &&
          other.source == this.source &&
          other.fetchedAt == this.fetchedAt);
}

class FxRatesCompanion extends UpdateCompanion<FxRateRow> {
  final Value<String> base;
  final Value<String> quote;
  final Value<DateTime> rateDate;
  final Value<Decimal> rate;
  final Value<FxSource> source;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const FxRatesCompanion({
    this.base = const Value.absent(),
    this.quote = const Value.absent(),
    this.rateDate = const Value.absent(),
    this.rate = const Value.absent(),
    this.source = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FxRatesCompanion.insert({
    required String base,
    required String quote,
    required DateTime rateDate,
    required Decimal rate,
    required FxSource source,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : base = Value(base),
       quote = Value(quote),
       rateDate = Value(rateDate),
       rate = Value(rate),
       source = Value(source),
       fetchedAt = Value(fetchedAt);
  static Insertable<FxRateRow> custom({
    Expression<String>? base,
    Expression<String>? quote,
    Expression<DateTime>? rateDate,
    Expression<String>? rate,
    Expression<String>? source,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (base != null) 'base': base,
      if (quote != null) 'quote': quote,
      if (rateDate != null) 'rate_date': rateDate,
      if (rate != null) 'rate': rate,
      if (source != null) 'source': source,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FxRatesCompanion copyWith({
    Value<String>? base,
    Value<String>? quote,
    Value<DateTime>? rateDate,
    Value<Decimal>? rate,
    Value<FxSource>? source,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return FxRatesCompanion(
      base: base ?? this.base,
      quote: quote ?? this.quote,
      rateDate: rateDate ?? this.rateDate,
      rate: rate ?? this.rate,
      source: source ?? this.source,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (quote.present) {
      map['quote'] = Variable<String>(quote.value);
    }
    if (rateDate.present) {
      map['rate_date'] = Variable<DateTime>(rateDate.value);
    }
    if (rate.present) {
      map['rate'] = Variable<String>(
        $FxRatesTable.$converterrate.toSql(rate.value),
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $FxRatesTable.$convertersource.toSql(source.value),
      );
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FxRatesCompanion(')
          ..write('base: $base, ')
          ..write('quote: $quote, ')
          ..write('rateDate: $rateDate, ')
          ..write('rate: $rate, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt, ')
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
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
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
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WatchlistTable extends Watchlist
    with TableInfo<$WatchlistTable, WatchlistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchlistTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id)',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [assetId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watchlist';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchlistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  WatchlistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchlistRow(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $WatchlistTable createAlias(String alias) {
    return $WatchlistTable(attachedDatabase, alias);
  }
}

class WatchlistRow extends DataClass implements Insertable<WatchlistRow> {
  final int assetId;
  final DateTime addedAt;
  const WatchlistRow({required this.assetId, required this.addedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  WatchlistCompanion toCompanion(bool nullToAbsent) {
    return WatchlistCompanion(assetId: Value(assetId), addedAt: Value(addedAt));
  }

  factory WatchlistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchlistRow(
      assetId: serializer.fromJson<int>(json['assetId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<int>(assetId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  WatchlistRow copyWith({int? assetId, DateTime? addedAt}) => WatchlistRow(
    assetId: assetId ?? this.assetId,
    addedAt: addedAt ?? this.addedAt,
  );
  WatchlistRow copyWithCompanion(WatchlistCompanion data) {
    return WatchlistRow(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchlistRow(')
          ..write('assetId: $assetId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchlistRow &&
          other.assetId == this.assetId &&
          other.addedAt == this.addedAt);
}

class WatchlistCompanion extends UpdateCompanion<WatchlistRow> {
  final Value<int> assetId;
  final Value<DateTime> addedAt;
  const WatchlistCompanion({
    this.assetId = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  WatchlistCompanion.insert({
    this.assetId = const Value.absent(),
    required DateTime addedAt,
  }) : addedAt = Value(addedAt);
  static Insertable<WatchlistRow> custom({
    Expression<int>? assetId,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  WatchlistCompanion copyWith({Value<int>? assetId, Value<DateTime>? addedAt}) {
    return WatchlistCompanion(
      assetId: assetId ?? this.assetId,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchlistCompanion(')
          ..write('assetId: $assetId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AssetLogosTable assetLogos = $AssetLogosTable(this);
  late final $PortfoliosTable portfolios = $PortfoliosTable(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $MovementsTable movements = $MovementsTable(this);
  late final $PriceQuotesTable priceQuotes = $PriceQuotesTable(this);
  late final $PricePointsTable pricePoints = $PricePointsTable(this);
  late final $FxRatesTable fxRates = $FxRatesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $WatchlistTable watchlist = $WatchlistTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    assetLogos,
    portfolios,
    assets,
    movements,
    priceQuotes,
    pricePoints,
    fxRates,
    settings,
    watchlist,
  ];
}

typedef $$AssetLogosTableCreateCompanionBuilder =
    AssetLogosCompanion Function({
      required String key,
      Value<Uint8List?> bytes,
      Value<bool> onDark,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$AssetLogosTableUpdateCompanionBuilder =
    AssetLogosCompanion Function({
      Value<String> key,
      Value<Uint8List?> bytes,
      Value<bool> onDark,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$AssetLogosTableFilterComposer
    extends Composer<_$AppDatabase, $AssetLogosTable> {
  $$AssetLogosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onDark => $composableBuilder(
    column: $table.onDark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetLogosTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetLogosTable> {
  $$AssetLogosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onDark => $composableBuilder(
    column: $table.onDark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetLogosTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetLogosTable> {
  $$AssetLogosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<bool> get onDark =>
      $composableBuilder(column: $table.onDark, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$AssetLogosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetLogosTable,
          AssetLogoRow,
          $$AssetLogosTableFilterComposer,
          $$AssetLogosTableOrderingComposer,
          $$AssetLogosTableAnnotationComposer,
          $$AssetLogosTableCreateCompanionBuilder,
          $$AssetLogosTableUpdateCompanionBuilder,
          (
            AssetLogoRow,
            BaseReferences<_$AppDatabase, $AssetLogosTable, AssetLogoRow>,
          ),
          AssetLogoRow,
          PrefetchHooks Function()
        > {
  $$AssetLogosTableTableManager(_$AppDatabase db, $AssetLogosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetLogosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetLogosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetLogosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<Uint8List?> bytes = const Value.absent(),
                Value<bool> onDark = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetLogosCompanion(
                key: key,
                bytes: bytes,
                onDark: onDark,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<Uint8List?> bytes = const Value.absent(),
                Value<bool> onDark = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => AssetLogosCompanion.insert(
                key: key,
                bytes: bytes,
                onDark: onDark,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetLogosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetLogosTable,
      AssetLogoRow,
      $$AssetLogosTableFilterComposer,
      $$AssetLogosTableOrderingComposer,
      $$AssetLogosTableAnnotationComposer,
      $$AssetLogosTableCreateCompanionBuilder,
      $$AssetLogosTableUpdateCompanionBuilder,
      (
        AssetLogoRow,
        BaseReferences<_$AppDatabase, $AssetLogosTable, AssetLogoRow>,
      ),
      AssetLogoRow,
      PrefetchHooks Function()
    >;
typedef $$PortfoliosTableCreateCompanionBuilder =
    PortfoliosCompanion Function({
      Value<int> id,
      required String name,
      Value<DateTime?> archivedAt,
      required DateTime createdAt,
    });
typedef $$PortfoliosTableUpdateCompanionBuilder =
    PortfoliosCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime?> archivedAt,
      Value<DateTime> createdAt,
    });

final class $$PortfoliosTableReferences
    extends BaseReferences<_$AppDatabase, $PortfoliosTable, PortfolioRow> {
  $$PortfoliosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MovementsTable, List<MovementRow>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'portfolios__id__movements__portfolio_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.portfolioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PortfoliosTableFilterComposer
    extends Composer<_$AppDatabase, $PortfoliosTable> {
  $$PortfoliosTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.portfolioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PortfoliosTableOrderingComposer
    extends Composer<_$AppDatabase, $PortfoliosTable> {
  $$PortfoliosTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PortfoliosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PortfoliosTable> {
  $$PortfoliosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.portfolioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PortfoliosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PortfoliosTable,
          PortfolioRow,
          $$PortfoliosTableFilterComposer,
          $$PortfoliosTableOrderingComposer,
          $$PortfoliosTableAnnotationComposer,
          $$PortfoliosTableCreateCompanionBuilder,
          $$PortfoliosTableUpdateCompanionBuilder,
          (PortfolioRow, $$PortfoliosTableReferences),
          PortfolioRow,
          PrefetchHooks Function({bool movementsRefs})
        > {
  $$PortfoliosTableTableManager(_$AppDatabase db, $PortfoliosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfoliosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortfoliosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortfoliosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PortfoliosCompanion(
                id: id,
                name: name,
                archivedAt: archivedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime?> archivedAt = const Value.absent(),
                required DateTime createdAt,
              }) => PortfoliosCompanion.insert(
                id: id,
                name: name,
                archivedAt: archivedAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PortfoliosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({movementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (movementsRefs) db.movements],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (movementsRefs)
                    await $_getPrefetchedData<
                      PortfolioRow,
                      $PortfoliosTable,
                      MovementRow
                    >(
                      currentTable: table,
                      referencedTable: $$PortfoliosTableReferences
                          ._movementsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PortfoliosTableReferences(
                            db,
                            table,
                            p0,
                          ).movementsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.portfolioId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PortfoliosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PortfoliosTable,
      PortfolioRow,
      $$PortfoliosTableFilterComposer,
      $$PortfoliosTableOrderingComposer,
      $$PortfoliosTableAnnotationComposer,
      $$PortfoliosTableCreateCompanionBuilder,
      $$PortfoliosTableUpdateCompanionBuilder,
      (PortfolioRow, $$PortfoliosTableReferences),
      PortfolioRow,
      PrefetchHooks Function({bool movementsRefs})
    >;
typedef $$AssetsTableCreateCompanionBuilder =
    AssetsCompanion Function({
      Value<int> id,
      required Market market,
      required String symbol,
      required String name,
      required AssetKind kind,
      required String currency,
      Value<String?> providerRef,
      Value<bool> isManual,
    });
typedef $$AssetsTableUpdateCompanionBuilder =
    AssetsCompanion Function({
      Value<int> id,
      Value<Market> market,
      Value<String> symbol,
      Value<String> name,
      Value<AssetKind> kind,
      Value<String> currency,
      Value<String?> providerRef,
      Value<bool> isManual,
    });

final class $$AssetsTableReferences
    extends BaseReferences<_$AppDatabase, $AssetsTable, AssetRow> {
  $$AssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MovementsTable, List<MovementRow>>
  _movementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.movements,
    aliasName: 'assets__id__movements__asset_id',
  );

  $$MovementsTableProcessedTableManager get movementsRefs {
    final manager = $$MovementsTableTableManager(
      $_db,
      $_db.movements,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PriceQuotesTable, List<PriceQuoteRow>>
  _priceQuotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.priceQuotes,
    aliasName: 'assets__id__price_quotes__asset_id',
  );

  $$PriceQuotesTableProcessedTableManager get priceQuotesRefs {
    final manager = $$PriceQuotesTableTableManager(
      $_db,
      $_db.priceQuotes,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceQuotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PricePointsTable, List<PricePointRow>>
  _pricePointsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pricePoints,
    aliasName: 'assets__id__price_points__asset_id',
  );

  $$PricePointsTableProcessedTableManager get pricePointsRefs {
    final manager = $$PricePointsTableTableManager(
      $_db,
      $_db.pricePoints,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pricePointsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WatchlistTable, List<WatchlistRow>>
  _watchlistRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.watchlist,
    aliasName: 'assets__id__watchlist__asset_id',
  );

  $$WatchlistTableProcessedTableManager get watchlistRefs {
    final manager = $$WatchlistTableTableManager(
      $_db,
      $_db.watchlist,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_watchlistRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Market, Market, String> get market =>
      $composableBuilder(
        column: $table.market,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AssetKind, AssetKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerRef => $composableBuilder(
    column: $table.providerRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isManual => $composableBuilder(
    column: $table.isManual,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> movementsRefs(
    Expression<bool> Function($$MovementsTableFilterComposer f) f,
  ) {
    final $$MovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableFilterComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> priceQuotesRefs(
    Expression<bool> Function($$PriceQuotesTableFilterComposer f) f,
  ) {
    final $$PriceQuotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceQuotes,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceQuotesTableFilterComposer(
            $db: $db,
            $table: $db.priceQuotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pricePointsRefs(
    Expression<bool> Function($$PricePointsTableFilterComposer f) f,
  ) {
    final $$PricePointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pricePoints,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PricePointsTableFilterComposer(
            $db: $db,
            $table: $db.pricePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> watchlistRefs(
    Expression<bool> Function($$WatchlistTableFilterComposer f) f,
  ) {
    final $$WatchlistTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.watchlist,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchlistTableFilterComposer(
            $db: $db,
            $table: $db.watchlist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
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

  ColumnOrderings<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerRef => $composableBuilder(
    column: $table.providerRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isManual => $composableBuilder(
    column: $table.isManual,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Market, String> get market =>
      $composableBuilder(column: $table.market, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AssetKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get providerRef => $composableBuilder(
    column: $table.providerRef,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isManual =>
      $composableBuilder(column: $table.isManual, builder: (column) => column);

  Expression<T> movementsRefs<T extends Object>(
    Expression<T> Function($$MovementsTableAnnotationComposer a) f,
  ) {
    final $$MovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movements,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.movements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> priceQuotesRefs<T extends Object>(
    Expression<T> Function($$PriceQuotesTableAnnotationComposer a) f,
  ) {
    final $$PriceQuotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceQuotes,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceQuotesTableAnnotationComposer(
            $db: $db,
            $table: $db.priceQuotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pricePointsRefs<T extends Object>(
    Expression<T> Function($$PricePointsTableAnnotationComposer a) f,
  ) {
    final $$PricePointsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pricePoints,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PricePointsTableAnnotationComposer(
            $db: $db,
            $table: $db.pricePoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> watchlistRefs<T extends Object>(
    Expression<T> Function($$WatchlistTableAnnotationComposer a) f,
  ) {
    final $$WatchlistTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.watchlist,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchlistTableAnnotationComposer(
            $db: $db,
            $table: $db.watchlist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetsTable,
          AssetRow,
          $$AssetsTableFilterComposer,
          $$AssetsTableOrderingComposer,
          $$AssetsTableAnnotationComposer,
          $$AssetsTableCreateCompanionBuilder,
          $$AssetsTableUpdateCompanionBuilder,
          (AssetRow, $$AssetsTableReferences),
          AssetRow,
          PrefetchHooks Function({
            bool movementsRefs,
            bool priceQuotesRefs,
            bool pricePointsRefs,
            bool watchlistRefs,
          })
        > {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Market> market = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<AssetKind> kind = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> providerRef = const Value.absent(),
                Value<bool> isManual = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                market: market,
                symbol: symbol,
                name: name,
                kind: kind,
                currency: currency,
                providerRef: providerRef,
                isManual: isManual,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Market market,
                required String symbol,
                required String name,
                required AssetKind kind,
                required String currency,
                Value<String?> providerRef = const Value.absent(),
                Value<bool> isManual = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                market: market,
                symbol: symbol,
                name: name,
                kind: kind,
                currency: currency,
                providerRef: providerRef,
                isManual: isManual,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$AssetsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                movementsRefs = false,
                priceQuotesRefs = false,
                pricePointsRefs = false,
                watchlistRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (movementsRefs) db.movements,
                    if (priceQuotesRefs) db.priceQuotes,
                    if (pricePointsRefs) db.pricePoints,
                    if (watchlistRefs) db.watchlist,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movementsRefs)
                        await $_getPrefetchedData<
                          AssetRow,
                          $AssetsTable,
                          MovementRow
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._movementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).movementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.assetId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (priceQuotesRefs)
                        await $_getPrefetchedData<
                          AssetRow,
                          $AssetsTable,
                          PriceQuoteRow
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._priceQuotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceQuotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.assetId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (pricePointsRefs)
                        await $_getPrefetchedData<
                          AssetRow,
                          $AssetsTable,
                          PricePointRow
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._pricePointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).pricePointsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.assetId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (watchlistRefs)
                        await $_getPrefetchedData<
                          AssetRow,
                          $AssetsTable,
                          WatchlistRow
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._watchlistRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).watchlistRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.assetId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetsTable,
      AssetRow,
      $$AssetsTableFilterComposer,
      $$AssetsTableOrderingComposer,
      $$AssetsTableAnnotationComposer,
      $$AssetsTableCreateCompanionBuilder,
      $$AssetsTableUpdateCompanionBuilder,
      (AssetRow, $$AssetsTableReferences),
      AssetRow,
      PrefetchHooks Function({
        bool movementsRefs,
        bool priceQuotesRefs,
        bool pricePointsRefs,
        bool watchlistRefs,
      })
    >;
typedef $$MovementsTableCreateCompanionBuilder =
    MovementsCompanion Function({
      Value<int> id,
      required int portfolioId,
      required MovementKind type,
      required DateTime occurredAt,
      Value<int?> assetId,
      Value<Decimal?> quantity,
      Value<Decimal?> unitPrice,
      required Decimal fee,
      required String currency,
      Value<Decimal?> amount,
      Value<Decimal?> taxWithheld,
      Value<String?> counterCurrency,
      Value<Decimal?> counterAmount,
      Value<String?> note,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$MovementsTableUpdateCompanionBuilder =
    MovementsCompanion Function({
      Value<int> id,
      Value<int> portfolioId,
      Value<MovementKind> type,
      Value<DateTime> occurredAt,
      Value<int?> assetId,
      Value<Decimal?> quantity,
      Value<Decimal?> unitPrice,
      Value<Decimal> fee,
      Value<String> currency,
      Value<Decimal?> amount,
      Value<Decimal?> taxWithheld,
      Value<String?> counterCurrency,
      Value<Decimal?> counterAmount,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$MovementsTableReferences
    extends BaseReferences<_$AppDatabase, $MovementsTable, MovementRow> {
  $$MovementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PortfoliosTable _portfolioIdTable(_$AppDatabase db) =>
      db.portfolios.createAlias('movements__portfolio_id__portfolios__id');

  $$PortfoliosTableProcessedTableManager get portfolioId {
    final $_column = $_itemColumn<int>('portfolio_id')!;

    final manager = $$PortfoliosTableTableManager(
      $_db,
      $_db.portfolios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_portfolioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('movements__asset_id__assets__id');

  $$AssetsTableProcessedTableManager? get assetId {
    final $_column = $_itemColumn<int>('asset_id');
    if ($_column == null) return null;
    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovementsTableFilterComposer
    extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<MovementKind, MovementKind, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get quantity =>
      $composableBuilder(
        column: $table.quantity,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get unitPrice =>
      $composableBuilder(
        column: $table.unitPrice,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get fee =>
      $composableBuilder(
        column: $table.fee,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get amount =>
      $composableBuilder(
        column: $table.amount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get taxWithheld =>
      $composableBuilder(
        column: $table.taxWithheld,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get counterCurrency => $composableBuilder(
    column: $table.counterCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get counterAmount =>
      $composableBuilder(
        column: $table.counterAmount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PortfoliosTableFilterComposer get portfolioId {
    final $$PortfoliosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portfolioId,
      referencedTable: $db.portfolios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfoliosTableFilterComposer(
            $db: $db,
            $table: $db.portfolios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxWithheld => $composableBuilder(
    column: $table.taxWithheld,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterCurrency => $composableBuilder(
    column: $table.counterCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterAmount => $composableBuilder(
    column: $table.counterAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PortfoliosTableOrderingComposer get portfolioId {
    final $$PortfoliosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portfolioId,
      referencedTable: $db.portfolios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfoliosTableOrderingComposer(
            $db: $db,
            $table: $db.portfolios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MovementsTable> {
  $$MovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MovementKind, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Decimal?, String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get taxWithheld =>
      $composableBuilder(
        column: $table.taxWithheld,
        builder: (column) => column,
      );

  GeneratedColumn<String> get counterCurrency => $composableBuilder(
    column: $table.counterCurrency,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Decimal?, String> get counterAmount =>
      $composableBuilder(
        column: $table.counterAmount,
        builder: (column) => column,
      );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PortfoliosTableAnnotationComposer get portfolioId {
    final $$PortfoliosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portfolioId,
      referencedTable: $db.portfolios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfoliosTableAnnotationComposer(
            $db: $db,
            $table: $db.portfolios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovementsTable,
          MovementRow,
          $$MovementsTableFilterComposer,
          $$MovementsTableOrderingComposer,
          $$MovementsTableAnnotationComposer,
          $$MovementsTableCreateCompanionBuilder,
          $$MovementsTableUpdateCompanionBuilder,
          (MovementRow, $$MovementsTableReferences),
          MovementRow,
          PrefetchHooks Function({bool portfolioId, bool assetId})
        > {
  $$MovementsTableTableManager(_$AppDatabase db, $MovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> portfolioId = const Value.absent(),
                Value<MovementKind> type = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<Decimal?> quantity = const Value.absent(),
                Value<Decimal?> unitPrice = const Value.absent(),
                Value<Decimal> fee = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<Decimal?> amount = const Value.absent(),
                Value<Decimal?> taxWithheld = const Value.absent(),
                Value<String?> counterCurrency = const Value.absent(),
                Value<Decimal?> counterAmount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MovementsCompanion(
                id: id,
                portfolioId: portfolioId,
                type: type,
                occurredAt: occurredAt,
                assetId: assetId,
                quantity: quantity,
                unitPrice: unitPrice,
                fee: fee,
                currency: currency,
                amount: amount,
                taxWithheld: taxWithheld,
                counterCurrency: counterCurrency,
                counterAmount: counterAmount,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int portfolioId,
                required MovementKind type,
                required DateTime occurredAt,
                Value<int?> assetId = const Value.absent(),
                Value<Decimal?> quantity = const Value.absent(),
                Value<Decimal?> unitPrice = const Value.absent(),
                required Decimal fee,
                required String currency,
                Value<Decimal?> amount = const Value.absent(),
                Value<Decimal?> taxWithheld = const Value.absent(),
                Value<String?> counterCurrency = const Value.absent(),
                Value<Decimal?> counterAmount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => MovementsCompanion.insert(
                id: id,
                portfolioId: portfolioId,
                type: type,
                occurredAt: occurredAt,
                assetId: assetId,
                quantity: quantity,
                unitPrice: unitPrice,
                fee: fee,
                currency: currency,
                amount: amount,
                taxWithheld: taxWithheld,
                counterCurrency: counterCurrency,
                counterAmount: counterAmount,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({portfolioId = false, assetId = false}) {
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
                    if (portfolioId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.portfolioId,
                                referencedTable: $$MovementsTableReferences
                                    ._portfolioIdTable(db),
                                referencedColumn: $$MovementsTableReferences
                                    ._portfolioIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (assetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assetId,
                                referencedTable: $$MovementsTableReferences
                                    ._assetIdTable(db),
                                referencedColumn: $$MovementsTableReferences
                                    ._assetIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$MovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovementsTable,
      MovementRow,
      $$MovementsTableFilterComposer,
      $$MovementsTableOrderingComposer,
      $$MovementsTableAnnotationComposer,
      $$MovementsTableCreateCompanionBuilder,
      $$MovementsTableUpdateCompanionBuilder,
      (MovementRow, $$MovementsTableReferences),
      MovementRow,
      PrefetchHooks Function({bool portfolioId, bool assetId})
    >;
typedef $$PriceQuotesTableCreateCompanionBuilder =
    PriceQuotesCompanion Function({
      Value<int> assetId,
      required Decimal price,
      Value<Decimal?> previousClose,
      required DateTime quotedAt,
      required DateTime fetchedAt,
      required QuoteSource source,
    });
typedef $$PriceQuotesTableUpdateCompanionBuilder =
    PriceQuotesCompanion Function({
      Value<int> assetId,
      Value<Decimal> price,
      Value<Decimal?> previousClose,
      Value<DateTime> quotedAt,
      Value<DateTime> fetchedAt,
      Value<QuoteSource> source,
    });

final class $$PriceQuotesTableReferences
    extends BaseReferences<_$AppDatabase, $PriceQuotesTable, PriceQuoteRow> {
  $$PriceQuotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('price_quotes__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PriceQuotesTableFilterComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get price =>
      $composableBuilder(
        column: $table.price,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get previousClose =>
      $composableBuilder(
        column: $table.previousClose,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get quotedAt => $composableBuilder(
    column: $table.quotedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuoteSource, QuoteSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceQuotesTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousClose => $composableBuilder(
    column: $table.previousClose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get quotedAt => $composableBuilder(
    column: $table.quotedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceQuotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Decimal, String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get previousClose =>
      $composableBuilder(
        column: $table.previousClose,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get quotedAt =>
      $composableBuilder(column: $table.quotedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuoteSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceQuotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceQuotesTable,
          PriceQuoteRow,
          $$PriceQuotesTableFilterComposer,
          $$PriceQuotesTableOrderingComposer,
          $$PriceQuotesTableAnnotationComposer,
          $$PriceQuotesTableCreateCompanionBuilder,
          $$PriceQuotesTableUpdateCompanionBuilder,
          (PriceQuoteRow, $$PriceQuotesTableReferences),
          PriceQuoteRow,
          PrefetchHooks Function({bool assetId})
        > {
  $$PriceQuotesTableTableManager(_$AppDatabase db, $PriceQuotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceQuotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceQuotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceQuotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                Value<Decimal> price = const Value.absent(),
                Value<Decimal?> previousClose = const Value.absent(),
                Value<DateTime> quotedAt = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<QuoteSource> source = const Value.absent(),
              }) => PriceQuotesCompanion(
                assetId: assetId,
                price: price,
                previousClose: previousClose,
                quotedAt: quotedAt,
                fetchedAt: fetchedAt,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                required Decimal price,
                Value<Decimal?> previousClose = const Value.absent(),
                required DateTime quotedAt,
                required DateTime fetchedAt,
                required QuoteSource source,
              }) => PriceQuotesCompanion.insert(
                assetId: assetId,
                price: price,
                previousClose: previousClose,
                quotedAt: quotedAt,
                fetchedAt: fetchedAt,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PriceQuotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assetId,
                                referencedTable: $$PriceQuotesTableReferences
                                    ._assetIdTable(db),
                                referencedColumn: $$PriceQuotesTableReferences
                                    ._assetIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$PriceQuotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceQuotesTable,
      PriceQuoteRow,
      $$PriceQuotesTableFilterComposer,
      $$PriceQuotesTableOrderingComposer,
      $$PriceQuotesTableAnnotationComposer,
      $$PriceQuotesTableCreateCompanionBuilder,
      $$PriceQuotesTableUpdateCompanionBuilder,
      (PriceQuoteRow, $$PriceQuotesTableReferences),
      PriceQuoteRow,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$PricePointsTableCreateCompanionBuilder =
    PricePointsCompanion Function({
      required int assetId,
      required DateTime at,
      required Decimal price,
      Value<int> rowid,
    });
typedef $$PricePointsTableUpdateCompanionBuilder =
    PricePointsCompanion Function({
      Value<int> assetId,
      Value<DateTime> at,
      Value<Decimal> price,
      Value<int> rowid,
    });

final class $$PricePointsTableReferences
    extends BaseReferences<_$AppDatabase, $PricePointsTable, PricePointRow> {
  $$PricePointsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('price_points__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PricePointsTableFilterComposer
    extends Composer<_$AppDatabase, $PricePointsTable> {
  $$PricePointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get price =>
      $composableBuilder(
        column: $table.price,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PricePointsTableOrderingComposer
    extends Composer<_$AppDatabase, $PricePointsTable> {
  $$PricePointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PricePointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PricePointsTable> {
  $$PricePointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PricePointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PricePointsTable,
          PricePointRow,
          $$PricePointsTableFilterComposer,
          $$PricePointsTableOrderingComposer,
          $$PricePointsTableAnnotationComposer,
          $$PricePointsTableCreateCompanionBuilder,
          $$PricePointsTableUpdateCompanionBuilder,
          (PricePointRow, $$PricePointsTableReferences),
          PricePointRow,
          PrefetchHooks Function({bool assetId})
        > {
  $$PricePointsTableTableManager(_$AppDatabase db, $PricePointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PricePointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PricePointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PricePointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<Decimal> price = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PricePointsCompanion(
                assetId: assetId,
                at: at,
                price: price,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int assetId,
                required DateTime at,
                required Decimal price,
                Value<int> rowid = const Value.absent(),
              }) => PricePointsCompanion.insert(
                assetId: assetId,
                at: at,
                price: price,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PricePointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assetId,
                                referencedTable: $$PricePointsTableReferences
                                    ._assetIdTable(db),
                                referencedColumn: $$PricePointsTableReferences
                                    ._assetIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$PricePointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PricePointsTable,
      PricePointRow,
      $$PricePointsTableFilterComposer,
      $$PricePointsTableOrderingComposer,
      $$PricePointsTableAnnotationComposer,
      $$PricePointsTableCreateCompanionBuilder,
      $$PricePointsTableUpdateCompanionBuilder,
      (PricePointRow, $$PricePointsTableReferences),
      PricePointRow,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$FxRatesTableCreateCompanionBuilder =
    FxRatesCompanion Function({
      required String base,
      required String quote,
      required DateTime rateDate,
      required Decimal rate,
      required FxSource source,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$FxRatesTableUpdateCompanionBuilder =
    FxRatesCompanion Function({
      Value<String> base,
      Value<String> quote,
      Value<DateTime> rateDate,
      Value<Decimal> rate,
      Value<FxSource> source,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$FxRatesTableFilterComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get base => $composableBuilder(
    column: $table.base,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get rateDate => $composableBuilder(
    column: $table.rateDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get rate =>
      $composableBuilder(
        column: $table.rate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FxSource, FxSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FxRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get base => $composableBuilder(
    column: $table.base,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get rateDate => $composableBuilder(
    column: $table.rateDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FxRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get base =>
      $composableBuilder(column: $table.base, builder: (column) => column);

  GeneratedColumn<String> get quote =>
      $composableBuilder(column: $table.quote, builder: (column) => column);

  GeneratedColumn<DateTime> get rateDate =>
      $composableBuilder(column: $table.rateDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FxSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$FxRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FxRatesTable,
          FxRateRow,
          $$FxRatesTableFilterComposer,
          $$FxRatesTableOrderingComposer,
          $$FxRatesTableAnnotationComposer,
          $$FxRatesTableCreateCompanionBuilder,
          $$FxRatesTableUpdateCompanionBuilder,
          (FxRateRow, BaseReferences<_$AppDatabase, $FxRatesTable, FxRateRow>),
          FxRateRow,
          PrefetchHooks Function()
        > {
  $$FxRatesTableTableManager(_$AppDatabase db, $FxRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FxRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FxRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FxRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> base = const Value.absent(),
                Value<String> quote = const Value.absent(),
                Value<DateTime> rateDate = const Value.absent(),
                Value<Decimal> rate = const Value.absent(),
                Value<FxSource> source = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FxRatesCompanion(
                base: base,
                quote: quote,
                rateDate: rateDate,
                rate: rate,
                source: source,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String base,
                required String quote,
                required DateTime rateDate,
                required Decimal rate,
                required FxSource source,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => FxRatesCompanion.insert(
                base: base,
                quote: quote,
                rateDate: rateDate,
                rate: rate,
                source: source,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FxRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FxRatesTable,
      FxRateRow,
      $$FxRatesTableFilterComposer,
      $$FxRatesTableOrderingComposer,
      $$FxRatesTableAnnotationComposer,
      $$FxRatesTableCreateCompanionBuilder,
      $$FxRatesTableUpdateCompanionBuilder,
      (FxRateRow, BaseReferences<_$AppDatabase, $FxRatesTable, FxRateRow>),
      FxRateRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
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
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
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
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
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
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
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
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
typedef $$WatchlistTableCreateCompanionBuilder =
    WatchlistCompanion Function({
      Value<int> assetId,
      required DateTime addedAt,
    });
typedef $$WatchlistTableUpdateCompanionBuilder =
    WatchlistCompanion Function({Value<int> assetId, Value<DateTime> addedAt});

final class $$WatchlistTableReferences
    extends BaseReferences<_$AppDatabase, $WatchlistTable, WatchlistRow> {
  $$WatchlistTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('watchlist__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WatchlistTableFilterComposer
    extends Composer<_$AppDatabase, $WatchlistTable> {
  $$WatchlistTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WatchlistTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchlistTable> {
  $$WatchlistTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WatchlistTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchlistTable> {
  $$WatchlistTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WatchlistTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchlistTable,
          WatchlistRow,
          $$WatchlistTableFilterComposer,
          $$WatchlistTableOrderingComposer,
          $$WatchlistTableAnnotationComposer,
          $$WatchlistTableCreateCompanionBuilder,
          $$WatchlistTableUpdateCompanionBuilder,
          (WatchlistRow, $$WatchlistTableReferences),
          WatchlistRow,
          PrefetchHooks Function({bool assetId})
        > {
  $$WatchlistTableTableManager(_$AppDatabase db, $WatchlistTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchlistTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchlistTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchlistTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => WatchlistCompanion(assetId: assetId, addedAt: addedAt),
          createCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                required DateTime addedAt,
              }) =>
                  WatchlistCompanion.insert(assetId: assetId, addedAt: addedAt),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WatchlistTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assetId,
                                referencedTable: $$WatchlistTableReferences
                                    ._assetIdTable(db),
                                referencedColumn: $$WatchlistTableReferences
                                    ._assetIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$WatchlistTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchlistTable,
      WatchlistRow,
      $$WatchlistTableFilterComposer,
      $$WatchlistTableOrderingComposer,
      $$WatchlistTableAnnotationComposer,
      $$WatchlistTableCreateCompanionBuilder,
      $$WatchlistTableUpdateCompanionBuilder,
      (WatchlistRow, $$WatchlistTableReferences),
      WatchlistRow,
      PrefetchHooks Function({bool assetId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AssetLogosTableTableManager get assetLogos =>
      $$AssetLogosTableTableManager(_db, _db.assetLogos);
  $$PortfoliosTableTableManager get portfolios =>
      $$PortfoliosTableTableManager(_db, _db.portfolios);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$MovementsTableTableManager get movements =>
      $$MovementsTableTableManager(_db, _db.movements);
  $$PriceQuotesTableTableManager get priceQuotes =>
      $$PriceQuotesTableTableManager(_db, _db.priceQuotes);
  $$PricePointsTableTableManager get pricePoints =>
      $$PricePointsTableTableManager(_db, _db.pricePoints);
  $$FxRatesTableTableManager get fxRates =>
      $$FxRatesTableTableManager(_db, _db.fxRates);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$WatchlistTableTableManager get watchlist =>
      $$WatchlistTableTableManager(_db, _db.watchlist);
}
