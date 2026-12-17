import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/models/models.dart';

part 'database.g.dart';

/// Money and quantities are stored as TEXT, never as REAL (R-82).
class DecimalConverter extends TypeConverter<Decimal, String> {
  const DecimalConverter();
  @override
  Decimal fromSql(String fromDb) => Decimal.parse(fromDb);
  @override
  String toSql(Decimal value) => value.toString();
}

/// Every event of a portfolio. See DESIGN, `movement`.
enum MovementKind { deposit, withdrawal, buy, sell, dividend, exchange }

enum QuoteSource { api, manual }

@DataClassName('PortfolioRow')
class Portfolios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('AssetRow')
class Assets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get market => textEnum<Market>()();
  TextColumn get symbol => text()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<AssetKind>()();
  TextColumn get currency => text()();
  TextColumn get providerRef => text().nullable()();
  BoolColumn get isManual => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {market, symbol},
  ];
}

@DataClassName('MovementRow')
class Movements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get portfolioId => integer().references(Portfolios, #id)();
  TextColumn get type => textEnum<MovementKind>()();
  DateTimeColumn get occurredAt => dateTime()();
  IntColumn get assetId => integer().nullable().references(Assets, #id)();
  TextColumn get quantity => text().map(const DecimalConverter()).nullable()();
  TextColumn get unitPrice => text().map(const DecimalConverter()).nullable()();
  TextColumn get fee => text().map(const DecimalConverter())();
  TextColumn get currency => text()();

  /// Deposit, withdrawal, dividend (net) or the amount an exchange takes out.
  TextColumn get amount => text().map(const DecimalConverter()).nullable()();
  TextColumn get taxWithheld =>
      text().map(const DecimalConverter()).nullable()();
  TextColumn get counterCurrency => text().nullable()();
  TextColumn get counterAmount =>
      text().map(const DecimalConverter()).nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// The last known price of each asset.
@DataClassName('PriceQuoteRow')
class PriceQuotes extends Table {
  IntColumn get assetId => integer().references(Assets, #id)();
  TextColumn get price => text().map(const DecimalConverter())();
  TextColumn get previousClose =>
      text().map(const DecimalConverter()).nullable()();
  DateTimeColumn get quotedAt => dateTime()();
  DateTimeColumn get fetchedAt => dateTime()();
  TextColumn get source => textEnum<QuoteSource>()();

  @override
  Set<Column> get primaryKey => {assetId};
}

/// Price history saved by the app on each refresh (and backfilled for
/// crypto). The charts are built from it.
@DataClassName('PricePointRow')
class PricePoints extends Table {
  IntColumn get assetId => integer().references(Assets, #id)();
  DateTimeColumn get at => dateTime()();
  TextColumn get price => text().map(const DecimalConverter())();

  @override
  Set<Column> get primaryKey => {assetId, at};
}

@DataClassName('FxRateRow')
class FxRates extends Table {
  TextColumn get base => text()();
  TextColumn get quote => text()();
  DateTimeColumn get rateDate => dateTime()();
  TextColumn get rate => text().map(const DecimalConverter())();
  TextColumn get source => textEnum<FxSource>()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {base, quote, rateDate};
}

/// The favorites (R-34): assets followed without being held. Their prices
/// refresh with the held ones.
@DataClassName('WatchlistRow')
class Watchlist extends Table {
  IntColumn get assetId => integer().references(Assets, #id)();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {assetId};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Logos downloaded once per asset ("us:VOO", "crypto:bitcoin"). A row
/// without bytes means none was found; it is retried after a while.
@DataClassName('AssetLogoRow')
class AssetLogos extends Table {
  TextColumn get key => text()();
  BlobColumn get bytes => blob().nullable()();

  /// Light logo on a transparent background: shown on a dark disc.
  BoolColumn get onDark => boolean().withDefault(const Constant(false))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    AssetLogos,
    Portfolios,
    Assets,
    Movements,
    PriceQuotes,
    PricePoints,
    FxRates,
    Settings,
    Watchlist,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// The database file on the device.
  factory AppDatabase.open() =>
      AppDatabase(driftDatabase(name: 'stocks_tracker'));

  static const defaultPortfolio = 'Principal';

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX movements_portfolio ON movements (portfolio_id)',
      );
      await customStatement(
        'CREATE INDEX movements_asset ON movements (asset_id)',
      );
      await into(portfolios).insert(
        PortfoliosCompanion.insert(
          name: defaultPortfolio,
          createdAt: DateTime.now(),
        ),
      );
    },
    onUpgrade: (m, from, to) async {
      // v3 measures each logo's brightness: logos saved by v2 are dropped
      // and downloaded again.
      if (from == 2) await m.deleteTable(assetLogos.actualTableName);
      if (from < 3) await m.createTable(assetLogos);
      if (from < 4) await m.createTable(watchlist);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
