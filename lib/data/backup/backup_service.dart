import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

import '../../domain/models/models.dart';
import '../../domain/services/position_engine.dart';
import '../db/database.dart';
import '../db/db_portfolio_repository.dart';

/// The file is not a backup of this app, or is damaged.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// A backup read from a file and checked, ready to restore.
class BackupPreview {
  const BackupPreview._(this._data, {required this.createdAt});

  final Map<String, Object?> _data;

  /// When the backup was made.
  final DateTime createdAt;

  int get portfolios => _list(_data, 'portfolios').length;
  int get assets => _list(_data, 'assets').length;
  int get movements => _list(_data, 'movements').length;
}

/// Manual backup and restore (R-03): the user's data as JSON, favorites
/// included. Caches that
/// can be downloaded again (prices, history, logos, exchange rates) and the
/// API keys are left out, so the file weighs a few KB and holds no secrets.
class BackupService {
  BackupService(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  static const app = 'stocks_tracker';
  static const format = 1;

  /// Settings that are user choices; the rest are cache bookkeeping.
  static const _userSettings = {'auto_refresh'};

  /// "stockstracker_2026-12-08.json".
  String fileName() {
    final t = _now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'stockstracker_${t.year}-${two(t.month)}-${two(t.day)}.json';
  }

  Future<String> export() async {
    final portfolios = await _db.select(_db.portfolios).get();
    final assets = await _db.select(_db.assets).get();
    final movements = await (_db.select(
      _db.movements,
    )..orderBy([(m) => OrderingTerm.asc(m.id)])).get();
    final settings = await (_db.select(
      _db.settings,
    )..where((s) => s.key.isIn(_userSettings))).get();
    final watchlist = await (_db.select(
      _db.watchlist,
    )..orderBy([(w) => OrderingTerm.asc(w.addedAt)])).get();

    String? date(DateTime? t) => t?.toUtc().toIso8601String();
    String? dec(Decimal? v) => v?.toString();

    return const JsonEncoder.withIndent('  ').convert({
      'app': app,
      'format': format,
      'createdAt': date(_now()),
      'portfolios': [
        for (final p in portfolios)
          {
            'id': p.id,
            'name': p.name,
            'archivedAt': date(p.archivedAt),
            'createdAt': date(p.createdAt),
          },
      ],
      'assets': [
        for (final a in assets)
          {
            'id': a.id,
            'market': a.market.name,
            'symbol': a.symbol,
            'name': a.name,
            'kind': a.kind.name,
            'currency': a.currency,
            'providerRef': a.providerRef,
            'isManual': a.isManual,
          },
      ],
      'movements': [
        for (final m in movements)
          {
            'id': m.id,
            'portfolioId': m.portfolioId,
            'type': m.type.name,
            'occurredAt': date(m.occurredAt),
            'assetId': m.assetId,
            'quantity': dec(m.quantity),
            'unitPrice': dec(m.unitPrice),
            'fee': dec(m.fee),
            'currency': m.currency,
            'amount': dec(m.amount),
            'taxWithheld': dec(m.taxWithheld),
            'counterCurrency': m.counterCurrency,
            'counterAmount': dec(m.counterAmount),
            'note': m.note,
            'createdAt': date(m.createdAt),
            'updatedAt': date(m.updatedAt),
          },
      ],
      'settings': {for (final s in settings) s.key: s.value},
      'watchlist': [
        for (final w in watchlist)
          {'assetId': w.assetId, 'addedAt': date(w.addedAt)},
      ],
    });
  }

  /// Reads and checks a backup without touching the database. Throws
  /// [BackupFormatException] if it is not a valid backup.
  BackupPreview read(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupFormatException('El archivo no es un respaldo (JSON).');
    }
    if (json is! Map<String, Object?> || json['app'] != app) {
      throw const BackupFormatException(
        'El archivo no es un respaldo de esta app.',
      );
    }
    final version = json['format'];
    if (version is! int || version > format) {
      throw const BackupFormatException(
        'El respaldo es de una versión más nueva de la app.',
      );
    }
    final createdAt = DateTime.tryParse('${json['createdAt']}');
    if (createdAt == null) {
      throw const BackupFormatException('Al respaldo le falta su fecha.');
    }
    // Parse every row now, so a damaged file fails here and not halfway
    // through the restore.
    _rows(json);
    return BackupPreview._(json, createdAt: createdAt.toLocal());
  }

  /// Replaces all the user's data with [backup], all or nothing. Throws
  /// [OversellException] (and changes nothing) if a sell in it exceeds
  /// what was held.
  Future<void> restore(BackupPreview backup) async {
    final rows = _rows(backup._data);
    await _db.transaction(() async {
      // The price history this phone already has is kept for the assets
      // that are also in the backup (same market and symbol), moved to
      // their ids in the backup. The rest is dropped.
      final oldKeys = {
        for (final a in await _db.select(_db.assets).get())
          a.id: '${a.market.name}:${a.symbol}',
      };
      final oldPoints = await _db.select(_db.pricePoints).get();
      final oldQuotes = await _db.select(_db.priceQuotes).get();
      final newIds = {
        for (final a in rows.assets)
          '${a.market.value.name}:${a.symbol.value}': a.id.value,
      };

      await _db.delete(_db.watchlist).go();
      await _db.delete(_db.pricePoints).go();
      await _db.delete(_db.priceQuotes).go();
      await _db.delete(_db.movements).go();
      await _db.delete(_db.assets).go();
      await _db.delete(_db.portfolios).go();

      for (final p in rows.portfolios) {
        await _db.into(_db.portfolios).insert(p);
      }
      for (final a in rows.assets) {
        await _db.into(_db.assets).insert(a);
      }
      int? moved(int oldId) => newIds[oldKeys[oldId]];
      await _db.batch((b) {
        b.insertAll(_db.pricePoints, [
          for (final p in oldPoints)
            if (moved(p.assetId) case final id?) p.copyWith(assetId: id),
        ]);
        b.insertAll(_db.priceQuotes, [
          for (final q in oldQuotes)
            if (moved(q.assetId) case final id?) q.copyWith(assetId: id),
        ]);
      });
      // Sync bookkeeping ("history:us:VOO", "backfill:crypto:BTC") only for
      // the assets whose history was kept; the others download it again.
      final stale = [
        for (final st
            in await (_db.select(_db.settings)..where(
                  (x) => x.key.like('history:%') | x.key.like('backfill:%'),
                ))
                .get())
          if (!newIds.containsKey(st.key.substring(st.key.indexOf(':') + 1)))
            st.key,
      ];
      await (_db.delete(_db.settings)..where((x) => x.key.isIn(stale))).go();

      for (final m in rows.movements) {
        await _db.into(_db.movements).insert(m);
      }
      for (final s in rows.settings) {
        await _db.into(_db.settings).insertOnConflictUpdate(s);
      }
      for (final w in rows.watchlist) {
        await _db.into(_db.watchlist).insert(w);
      }
      if (rows.portfolios.isEmpty) {
        await _db
            .into(_db.portfolios)
            .insert(
              PortfoliosCompanion.insert(
                name: AppDatabase.defaultPortfolio,
                createdAt: _now(),
              ),
            );
      }

      // Every position replayed: an oversell rolls everything back.
      final repo = DbPortfolioRepository(_db);
      final pairs =
          await (_db.selectOnly(_db.movements, distinct: true)
                ..addColumns([_db.movements.portfolioId, _db.movements.assetId])
                ..where(_db.movements.assetId.isNotNull()))
              .get();
      final assets = {
        for (final a in await _db.select(_db.assets).get())
          a.id: assetFromRow(a),
      };
      for (final r in pairs) {
        final asset = assets[r.read(_db.movements.assetId)!]!;
        final pid = '${r.read(_db.movements.portfolioId)!}';
        computePosition(await repo.movementsOf(pid, asset), Decimal.zero);
      }
    });
  }

  ({
    List<PortfoliosCompanion> portfolios,
    List<AssetsCompanion> assets,
    List<MovementsCompanion> movements,
    List<SettingsCompanion> settings,
    List<WatchlistCompanion> watchlist,
  })
  _rows(Map<String, Object?> json) {
    try {
      final portfolios = [
        for (final p in _list(json, 'portfolios'))
          PortfoliosCompanion.insert(
            id: Value(p['id']! as int),
            name: p['name']! as String,
            archivedAt: Value(_date(p['archivedAt'])),
            createdAt: _date(p['createdAt'])!,
          ),
      ];
      final assets = [
        for (final a in _list(json, 'assets'))
          AssetsCompanion.insert(
            id: Value(a['id']! as int),
            market: Market.values.byName(a['market']! as String),
            symbol: a['symbol']! as String,
            name: a['name']! as String,
            kind: AssetKind.values.byName(a['kind']! as String),
            currency: a['currency']! as String,
            providerRef: Value(a['providerRef'] as String?),
            isManual: Value(a['isManual'] as bool? ?? false),
          ),
      ];
      final movements = [
        for (final m in _list(json, 'movements'))
          MovementsCompanion.insert(
            id: Value(m['id']! as int),
            portfolioId: m['portfolioId']! as int,
            type: MovementKind.values.byName(m['type']! as String),
            occurredAt: _date(m['occurredAt'])!,
            assetId: Value(m['assetId'] as int?),
            quantity: Value(_dec(m['quantity'])),
            unitPrice: Value(_dec(m['unitPrice'])),
            fee: _dec(m['fee'])!,
            currency: m['currency']! as String,
            amount: Value(_dec(m['amount'])),
            taxWithheld: Value(_dec(m['taxWithheld'])),
            counterCurrency: Value(m['counterCurrency'] as String?),
            counterAmount: Value(_dec(m['counterAmount'])),
            note: Value(m['note'] as String?),
            createdAt: _date(m['createdAt'])!,
            updatedAt: _date(m['updatedAt'])!,
          ),
      ];
      final settings = [
        for (final MapEntry(:key, :value)
            in ((json['settings'] as Map<String, Object?>?) ?? {}).entries)
          if (_userSettings.contains(key))
            SettingsCompanion.insert(key: key, value: value! as String),
      ];
      // Backups made before the favorites existed have no "watchlist".
      final assetIds = {for (final a in assets) a.id.value};
      final watchlist = [
        if (json['watchlist'] != null)
          for (final w in _list(json, 'watchlist'))
            if (assetIds.contains(w['assetId']))
              WatchlistCompanion.insert(
                assetId: Value(w['assetId']! as int),
                addedAt: _date(w['addedAt'])!,
              )
            else
              throw const BackupFormatException(
                'El respaldo está dañado o incompleto.',
              ),
      ];
      return (
        portfolios: portfolios,
        assets: assets,
        movements: movements,
        settings: settings,
        watchlist: watchlist,
      );
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      throw const BackupFormatException(
        'El respaldo está dañado o incompleto.',
      );
    }
  }

  static DateTime? _date(Object? v) =>
      v == null ? null : DateTime.parse(v as String).toLocal();

  static Decimal? _dec(Object? v) =>
      v == null ? null : Decimal.parse(v as String);
}

List<Map<String, Object?>> _list(Map<String, Object?> json, String key) {
  final v = json[key];
  if (v is! List) {
    throw BackupFormatException('Al respaldo le falta "$key".');
  }
  return [
    for (final e in v)
      if (e is Map<String, Object?>)
        e
      else
        throw const BackupFormatException(
          'El respaldo está dañado o incompleto.',
        ),
  ];
}
