# Stocks Tracker

App móvil personal para llevar las compras, ventas y dividendos de acciones y ETF de EE. UU., valores de la Bolsa de Valores de Lima (BVL) y cripto, en varios portafolios.

Todo vive en el teléfono: no hay cuentas, servidor ni nube. Los precios se obtienen de APIs gratuitas.

## Qué hace

- **Portafolios.** Puedes ver cada portafolio por separado o todos juntos ("Todos"), con su valor, la variación en el período y un gráfico de 1D, 1W, 1M, 1Y y todo el historial.
- **Operaciones.** Registra compras, ventas y dividendos con fecha, hora y comisión. El precio se ingresa por unidad o como total, y la app no deja vender más de lo que tienes.
- **Cash por moneda.** Registra depósitos, retiros y cambios entre USD y PEN. El saldo no se guarda: siempre se calcula a partir de los movimientos.
- **Detalle de cada activo.** Precio con gráfico, costo promedio, ganancia realizada y no realizada, dividendos y una línea de tiempo con tus operaciones.
- **Precios en vivo.** Se actualizan cada 60 s, solo durante el horario de cada mercado. La cripto se actualiza 24/7.
- **Historial de precios.** Para EE. UU. se descargan 2 años de cierres diarios y la última semana por hora. La cripto usa el historial de CoinGecko.
- **Logos reales** de las acciones y criptos de EE. UU. Los valores de la BVL se muestran con sus iniciales.
- **Importar desde Delta.** Lee el CSV que exporta la app Delta y lo carga en el portafolio que elijas. Luego verifica que el cash coincida con el de Delta.

## Fuentes de datos

| Dato | Fuente | Key |
|---|---|---|
| Precios de EE. UU. y búsqueda | Finnhub | Sí (gratis) |
| Historial de EE. UU. | Massive (antes Polygon.io), plan gratuito | Opcional |
| Precios y búsqueda en la BVL | `dataondemand.bvl.com.pe` (no oficial) | No |
| Cripto: precios, historial y logos | CoinGecko | Opcional |
| Logos de EE. UU. | Financial Modeling Prep (imágenes públicas) | No |
| Tipo de cambio USD/PEN | BCRP, serie `PD04640PD` (venta SBS), una vez al día | No |

Las keys se ingresan en **Ajustes** y se guardan en el almacenamiento seguro del teléfono. Nunca van en el código.

## Stack

Usa Flutter, Riverpod, drift (SQLite), `decimal` y `flutter_secure_storage`, más `fl_chart` para los gráficos.

Todo el dinero y las cantidades usan decimales exactos (`decimal`), guardados como texto. Nunca se usa `double`.

## Cómo correrlo

```bash
flutter pub get
flutter test
flutter analyze

# Android (dispositivo conectado)
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk

# Simulador de iOS
flutter build ios --simulator --debug
xcrun simctl install booted build/ios/iphonesimulator/Runner.app
xcrun simctl launch booted com.ludk.stocksTracker
```

Si cambias una tabla de drift, vuelve a generar `database.g.dart` con `dart run build_runner build`.

## Estructura

```
lib/
  core/       tema, formato y widgets compartidos
  domain/     modelos y motor de cálculo (Dart puro, sin Flutter ni drift)
  data/       base de datos, proveedores de precios, importación de Delta y keys
  features/   pantallas: portafolio, detalle, operación, cash, búsqueda y ajustes
test/         tests con base en memoria y sin red
```

## Documentación

- `REQUIREMENTS.md`: el alcance, con los requerimientos (R-xx) y las decisiones (D-xx).
- `DESIGN.md`: el modelo de datos, las reglas de cálculo, los proveedores y el mapa de pantallas.
- `ARCHITECTURE.md`: las capas, cómo se reutilizan los componentes y cómo funciona la capa de datos.
- Lo pendiente está en los [issues de GitHub](https://github.com/ludk17/stock-tracker/issues).
- `CLAUDE.md`: las reglas para trabajar en el código.
