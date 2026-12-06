# Arquitectura

La app ya funciona con datos reales: SQLite local (drift), precios de Finnhub, la BVL y CoinGecko, y el tipo de cambio del BCRP. El mock de la primera etapa se eliminó; la sección 9 describe la capa de datos real.

**Objetivo de la primera etapa (cumplido):** la pantalla **Portafolio** con una arquitectura que permitiera cambiar el mock por drift y las APIs reales **sin tocar los widgets**.

## 1. La pantalla

```
┌─────────────────────────────────────────┐
│ [Todos] [USA] [BVL] [Cripto]            │  ← PortfolioSelector
│                                         │
│ $48,215.30                              │  ← ValueHeader (siempre en USD)
│ ▲ +$412.18 (+0.86%) · Hoy               │    el cambio sigue al rango elegido
│                                         │
│ ╭─╮    ╭──╮  ╭╮                         │  ← PerformanceChart
│ ╯ ╰────╯  ╰──╯╰───                      │
│ 1H  [1D]  1W  1M  YTD  1Y  ALL          │  ← RangeSelector (por defecto 1D)
│                                         │
│ Cash disponible             $3,120.00   │  ← CashSummary
│   USD $2,400.00 · PEN S/ 2,498.40       │    (desglose por moneda)
│                                         │
│ Activos                                 │  ← HoldingsList, ordenada por valor ↓
│ (VOO) Vanguard S&P 500   $18,400.00     │  ← HoldingTile
│       15 acc                 ▲ +1.2%    │
│ (BTC) Bitcoin            $12,050.00     │
│       0.125 BTC              ▼ −0.8%    │
│ (BAP) Credicorp           $6,210.00     │
│ ...                                     │
└─────────────────────────────────────────┘
  [Portafolio] [Buscar] [Ajustes]           ← AppShell (tab bar)
```

**Comportamiento:**
- **Todos** es una **vista consolidada**, no un portafolio guardado. Suma USA, BVL y Cripto.
- Cada portafolio tiene su propio cash. En **Todos**, el cash total se convierte a USD y se muestra el desglose por moneda.
- **Todos los totales se muestran en USD.** Los activos de la BVL que cotizan en PEN se convierten con el último tipo de cambio guardado (BCRP o manual).
- **RangeSelector:** las opciones son 1H · 1D · 1W · 1M · YTD · 1Y · ALL, con **1D por defecto**. El cambio del encabezado corresponde al rango elegido: en 1D es "Hoy" y se compara con el cierre anterior; en los demás rangos se compara con el primer punto de la serie.
- El % de cada fila de la lista también sigue al rango elegido.
- **Lista:** se ordena por valor de mercado en USD, de mayor a menor. En **Todos**, si el mismo activo está en varios portafolios, aparece en una sola fila con las cantidades sumadas.
- *(Nice to have)* Al arrastrar el dedo sobre el gráfico, el encabezado muestra el valor y la fecha del punto tocado.

## 2. La clave de la reutilización: una pantalla y un parámetro

```dart
sealed class PortfolioScope { }
class AllPortfolios extends PortfolioScope { }
class SinglePortfolio extends PortfolioScope { final String portfolioId; }
```

`PortfolioOverviewScreen` recibe un `PortfolioScope`. Cambiar de chip solo cambia el scope, y la pantalla y sus widgets son exactamente los mismos. "Todos" no tiene ningún código especial en la UI: la agregación vive en la capa de datos y de dominio.

## 3. Capas

```
UI (widgets presentacionales)   ← reciben datos listos y callbacks, no conocen providers
        ↑
Screens / controllers (Riverpod) ← leen el scope y el rango, piden datos y arman view-models
        ↑
Domain (Dart puro)              ← modelos + cálculos: valor, cambio, agregación, conversión
        ↑
Data (repositorios)             ← interfaz abstracta; DbPortfolioRepository (drift) + servicios de precios
```

**Reglas:**
1. **Los widgets de `core/widgets` y `features/*/widgets` son presentacionales.** Reciben datos por constructor y no leen providers. Esto permite reusarlos y probarlos aislados, y en el futuro mostrarlos en un catálogo de componentes.
2. **Solo las screens leen providers** y pasan los datos hacia abajo.
3. **El dominio no importa Flutter.** Los cálculos de este MVP (sumar portafolios, el cambio por rango, la conversión a USD) son los mismos que va a usar la app real.
4. **La UI depende de la interfaz `PortfolioRepository`, nunca de la implementación.** Cambiar de implementación es cambiar un único provider (`portfolioRepositoryProvider`).

## 4. Estructura de carpetas

```
lib/
  main.dart
  app.dart                      # MaterialApp: solo el tema oscuro y la navegación
  core/
    theme/                      # AppColors, AppSpacing, AppTypography, appTheme (solo oscuro)
    format/                     # formatMoney, formatPercent, formatQuantity (decimal-safe)
    widgets/                    # componentes genéricos, sin lógica de negocio
      money_text.dart           # monto con moneda y tamaños (display, title, body)
      change_badge.dart         # ▲/▼ con monto y/o % y color verde, rojo o neutro
      segmented_chips.dart      # SegmentedChips<T>: se usa para portafolios Y para rangos
      asset_avatar.dart         # círculo con logo o iniciales y color por mercado
      app_card.dart
      section_header.dart
  domain/
    models/                     # Portfolio, Asset, Holding, CashBalance, PricePoint,
                                # ChartRange, PortfolioScope, PortfolioSnapshot
    services/                   # position_engine, trade_preview, portfolio_math,
                                # history, market_hours (funciones puras)
  data/
    portfolio_repository.dart   # interfaz abstracta
    db/                         # drift: database.dart, db_portfolio_repository.dart,
                                # market_store.dart
    market/                     # adaptadores (Finnhub, BVL, CoinGecko, BCRP),
                                # market_search.dart, price_service.dart
    settings/api_key_store.dart # keys en almacenamiento seguro
  features/
    shell/                      # AppShell: tab bar y ciclo de refresco de 60 s
    cash/                       # depósito, retiro y cambio de moneda
    market/                     # providers de precios, tipo de cambio y refresco
    settings/                   # Ajustes
    portfolio/
      portfolio_overview_screen.dart
      portfolio_providers.dart  # scope, rango, snapshot
      widgets/
        value_header.dart
        performance_chart.dart  # envuelve fl_chart
        cash_summary.dart
        holding_tile.dart       # se reusará en Buscar y en Detalle de activo
        holdings_list.dart
test/
  domain/                       # agregación, cambio por rango, conversión, orden
  widgets/                      # golden o widget tests de los componentes core
```

## 5. Contratos principales

```dart
abstract class PortfolioRepository {
  Future<List<Portfolio>> portfolios();
  // Todo lo que necesita la pantalla para un scope y un rango, en USD.
  Future<PortfolioOverview> overview(PortfolioScope scope, ChartRange range);

  // Detalle de un activo dentro del scope, en la moneda del activo.
  Future<AssetDetail> assetDetail(PortfolioScope scope, Asset asset, ChartRange range);
}

class PortfolioOverview {
  final Decimal totalValueUsd;      // holdings + cash
  final Decimal cashUsd;
  final List<CashBalance> cashByCurrency;
  final List<Holding> holdings;     // ya ordenados por valor de mercado ↓
  final List<PricePoint> history;   // el último punto es igual a totalValueUsd
}

class Holding {
  final Asset asset;                // symbol, name, market, currency
  final Decimal quantity;
  final Decimal marketValueUsd;
  final Decimal changePct;          // del rango elegido
}
```

Los view-models (`ValueHeaderData`, etc.) los arma la screen a partir del snapshot y la serie. Los widgets nunca hacen cálculos.

## 5b. Detalle de activo

`AssetDetailScreen(asset, scope)` reutiliza `ValueHeader`, `PerformanceChart` y `SegmentedChips` (los mismos componentes que Portafolio, ahora en `core/widgets`). Sus componentes propios son `PositionCard` y `MovementTile`.

- La posición sale de `computePosition()` (`domain/services/position_engine.dart`), que es lógica pura:
  - recorre los movimientos en orden y aplica el costo promedio ponderado (incluye las comisiones) por portafolio;
  - en "Todos" suma los resultados de cada portafolio;
  - rechaza ventas que superan lo que se tenía en esa fecha (`OversellException`).

## 6. Dependencias

`flutter_riverpod`, `decimal`, `intl` (formato de números), `fl_chart`, `http`, `flutter_secure_storage` (API keys) y `drift` + `drift_flutter` (SQLite). En desarrollo, `drift_dev` y `build_runner` generan `database.g.dart`: después de cambiar una tabla, correr `dart run build_runner build`.

drift está fijado en `<2.35`: la 2.35 necesita un `analyzer` más nuevo que el `meta` que fija el SDK de Flutter.

## 7. Fuera de este MVP

Editar y borrar movimientos (R-43), renombrar y archivar portafolios, la moneda de visualización PEN (R-09), el alta manual de activos (R-33), exportar y respaldar (R-80, R-03). La pestaña **Buscar** sigue siendo un placeholder; la búsqueda se abre con la lupa de Portafolio y desde Registrar operación.

## 8. Búsqueda real

La búsqueda consulta los proveedores reales.

- `data/market/`: un adaptador `QuoteProvider` por mercado (por ahora solo `search`) y `MarketSearch`, que los consulta en paralelo, ordena los resultados (ticker exacto, prefijo de ticker, prefijo de nombre) y reporta por separado el mercado que falla, sin ocultar los demás.
  - `FinnhubProvider` (EE. UU.): `search?exchange=US`, y luego `quote` para los primeros 6 resultados. Los precios se guardan en caché 60 s. Necesita una API key.
  - `BvlProvider`: un POST trae todo el mercado, que se filtra en el teléfono (sin distinguir mayúsculas ni tildes). Se guarda en caché 60 s y, si falla, usa el último listado.
  - `CoinGeckoProvider`: `search` y un solo `simple/price` para todos los resultados. Funciona sin key; la key Demo es opcional. Deja una moneda por ticker (la de mayor capitalización), porque un activo se identifica por ticker + mercado.
- `data/settings/api_key_store.dart`: las keys se guardan en Keychain/Keystore. Se ingresan en **Ajustes**.
- El picker espera 400 ms después de la última tecla antes de buscar y tiene chips de mercado. Al elegir un activo llama a `PortfolioRepository.registerAsset(quote)`, que lo guarda en la tabla `asset` con el precio de la búsqueda (R-32).

## 9. Datos reales

- **Base de datos** (`data/db/database.dart`): las tablas de DESIGN §2 más `price_point` (historial de precios para los gráficos). La primera vez crea el portafolio "Principal". Montos y cantidades en TEXT con `DecimalConverter`.
- **`DbPortfolioRepository`**: posiciones, cash e historial se derivan siempre recorriendo los movimientos. Sin cotización guardada, un activo se valora al precio de su última compra o venta.
- **`MarketStore`**: cotizaciones, puntos de historial (como máximo uno cada 2 min por activo), tipo de cambio y ajustes. `compactPoints` deja un punto por hora después de 2 días y uno por día después de 60.
- **`PriceService`** (`data/market/price_service.dart`): actualiza los activos con movimientos. Pide un mercado solo si está en horario o si todavía no tiene el cierre más reciente (`domain/services/market_hours.dart`; EE. UU. 9:30–16:00 ET con horario de verano, BVL 9:00–16:00 Lima, cripto 24/7). Con `force` (pull-to-refresh, guardar una key) pide todo. Para cada cripto trae una vez el historial de CoinGecko (365 días y 30 días).
- **`FxService`**: BCRP una vez por día calendario en la primera apertura, y si no, solo con el botón de Ajustes. Permite un valor manual.
- **El ciclo de 60 s** vive en `AppShell`: al abrir, tipo de cambio si toca, compactación y refresco; luego un `Timer` que se pausa en segundo plano y respeta el switch de Ajustes. `marketSyncEnabledProvider` lo apaga en los tests.
- **Gráficos** (`domain/services/history.dart`): el valor del portafolio en cada punto es lo que se tenía en ese momento × el precio de entonces (el último punto guardado, o el precio de la última compra o venta si todavía no hay puntos) + el cash de entonces. El cambio del encabezado resta los depósitos y retiros del rango (`netFlowsUsd`), así que depositar no cuenta como ganancia.
- **Cash** (`features/cash/`): depósito, retiro y cambio de moneda. Se abre tocando la tarjeta de cash.
- **Historial de EE. UU.** (`data/market/history_service.dart`, `massive_provider.dart`): con la key gratuita de Massive (antes Polygon.io), que el usuario pega en Ajustes, la app baja los cierres diarios de los últimos 2 años y los precios por hora de la última semana, solo de la sesión regular y sin ajustar por splits ni dividendos, para que coincidan con las operaciones. Corre al abrir la app y al volver a ella, como mucho una vez por sesión cerrada, y después de la primera vez solo baja lo nuevo. Espacia las consultas 13 s por el límite de 5 por minuto del plan gratuito; ante un 429 espera un minuto y reintenta una vez. Sin key no hace nada y los gráficos siguen usando el precio de las operaciones antes del primer precio guardado.
- **Logos** (`data/market/logo_service.dart`): cada logo se descarga una sola vez y se guarda en la tabla `asset_logos`. Las acciones y ETF de EE. UU. vienen de Financial Modeling Prep (`/image-stock/{TICKER}.png`, sin key; un ETF muestra el logo de su gestora) y las criptos de CoinGecko (`coins/markets`). Al guardarlo se mide su brillo: un logo claro sobre fondo transparente (el blanco de Invesco en QQQ) se dibuja sobre un círculo oscuro en lugar del blanco. La BVL no tiene fuente. Se sincroniza después de cada refresco de precios, no al mismo tiempo, porque CoinGecko sin key rechaza una ráfaga de consultas. Si no falta ningún logo, no hace ninguna consulta. Un error de red o un rechazo (como el límite de consultas) se reintenta a los 5 minutos, y un logo no encontrado, a los 30 días. Las pantallas leen `logoOfProvider` y le pasan el logo a `AssetAvatar`, que dibuja las iniciales si no lo hay.
- **Importar de Delta** (`data/import/`, Ajustes → Datos): lee el CSV de Delta y lo importa en un solo portafolio (Principal por defecto), todo o nada. Omite las filas `SYNC-BASE-HOLDINGS`, porque la app deriva el cash de cada operación. Una operación sin su fila SYNC (una recompensa) recibe un depósito o retiro que la compensa, para que el cash coincida con el de Delta. No deja importar el mismo archivo dos veces.

