# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Status

The app runs on real data: a local SQLite database (drift), prices from Finnhub, the BVL and CoinGecko, US price history from Massive (free plan, optional key), and USD/PEN from the BCRP. There is no mock anymore. The source of truth for scope is `REQUIREMENTS.md`, whose requirement IDs (R-xx) and decisions (D-xx) are referenced in discussion. `DESIGN.md` holds the data model, the calculation rules, the provider adapters and the screen map. Keep both documents in sync when a decision changes. `ARCHITECTURE.md` describes the layering and component-reuse rules for the UI, and how the real data layer works (§8–9). Pending work lives in the GitHub issues (`gh issue list -R ludk17/stock-tracker`), not in a file.

UI rules:
- Widgets are presentational: they take data through constructors and never read providers. Only screens read providers.
- "Todos" is a `PortfolioScope` (all portfolios), not a stored portfolio. Aggregation lives in the domain layer, never in widgets.
- The UI depends on the abstract `PortfolioRepository` (implemented by `DbPortfolioRepository`). The stack is Flutter (mobile) with local SQLite.
- Tests use an in-memory database and no network: `test/support/test_app.dart` (`memoryDb()`, `testOverrides()`).

## Commands

```bash
flutter analyze
flutter test
flutter test test/domain/portfolio_math_test.dart      # a single file
flutter test --plain-name 'a deposit is a flow, not a gain'   # a single test
dart format lib test
dart run build_runner build   # after changing a drift table (regenerates database.g.dart)

# Simulator (iPhone 17 Pro)
flutter build ios --simulator --debug
xcrun simctl install booted build/ios/iphonesimulator/Runner.app
xcrun simctl launch booted com.ludk.stocksTracker

# User's iPhone (signing team already set in the Xcode project)
flutter build ios --release && flutter install -d <device-id> --release
```

iOS build quirks:
- The deployment target is iOS 15.0, because Xcode 27 rejects 13.0.
- `ios/Flutter/{Debug,Release}.xcconfig` exclude x86_64 for the simulator, because the Flutter simulator engine is arm64 only.

The user writes in Spanish. Reply in Spanish.

## Product

A personal, single-user mobile app to track buys, sells and dividends for US stocks and ETFs, BVL (Lima) securities and crypto across multiple portfolios. It has a consolidated view and a per-portfolio view, a multi-currency cash ledger (USD and PEN, extensible), and prices refreshed every 60 s while the app is open or manually from free APIs.

## Planned architecture (see DESIGN.md)

- **Stack:** Flutter, drift (SQLite), Riverpod, the `decimal` package (stored as TEXT), `flutter_secure_storage` and `fl_chart`.
- **`movement` is the single event table.** Every portfolio event is a row in it: deposits, withdrawals, buys, sells, dividends and FX exchanges. Positions, cash and P&L are all derived by replaying movements in order.
- **The calculation engine is pure Dart**, with no Flutter or drift imports. It is the most test-critical code.

## Non-negotiable constraints

- **Dark mode only.** Do not add a light theme or a theme toggle.
- **On-device only.** No auth, no backend and no cloud. Data lives in a local SQLite database.
- **API keys** are entered by the user in Settings and stored in secure storage. They are never hardcoded.
- **Exact decimals for money and quantities.** Never use `double`. Crypto quantities need 8 or more decimal places.

## Domain rules that span the app

- **Multi-currency.** Every asset has a quote currency, every operation is recorded in its own currency, and each portfolio holds a cash balance per currency. Views that mix currencies convert to a user-selected display currency using the stored FX rate.
- **Cash is derived, not stored.** It is the sum of the ledger: deposits, withdrawals, buys, sells, fees, net dividends and currency exchanges. Editing or deleting any operation must leave every derived total correct.
- **Buys and sells** are entered as quantity, a separate commission, and either the unit price or the total amount. The missing value is computed. Each buy is stored as its own record and never merged.
- **Dividends** are entered as gross total plus tax withheld; the net is computed as gross − tax. They are stored as net + tax. Only the net amount enters cash.
- **Cost basis is weighted average and includes commissions.** Realized P&L on a sell uses the average cost in effect at the sell date. The asset detail screen also shows each buy's own P&L against the current price. That figure is informational only: totals and reports always use average cost.
- **Price providers sit behind a common interface** with one adapter per market or provider. Fetch in batches, cache the last price with its timestamp, poll each market only during its trading hours (crypto 24/7), and stay within free-tier limits. BVL quotes come from the unofficial, undocumented endpoint `dataondemand.bvl.com.pe`, which returns the whole market in one POST. Its adapter must fail soft: fall back to the cached price, with manual entry as a last resort. USD/PEN comes from the BCRP stats API (series `PD04640PD`, SBS sell rate). Fetch it automatically at most once per calendar day, on the first app open that day, and otherwise only when the user taps refresh. Never fetch it in the 60 s refresh loop. BCRP publishes with a lag; skip `"n.d."` values and use the latest available rate.
- **An asset is identified by ticker + market.** The same ticker can exist on both the US market and the BVL (for example AAPL in US$ on the BVL).
- **Platforms:** iOS first, Android later. Avoid iOS-only APIs unless there is an Android equivalent.
