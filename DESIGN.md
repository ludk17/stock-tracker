# Stocks Tracker: diseño v1

Este documento traduce `REQUIREMENTS.md` a un modelo de datos, reglas de cálculo y pantallas. Es un borrador para revisar antes de escribir código.

## 1. Stack propuesto

| Capa | Elección | Por qué |
|---|---|---|
| App | Flutter, iOS primero | D-07 |
| Base de datos | SQLite con **drift** | Tipado, migraciones y queries reactivas (la UI se actualiza sola cuando cambian los datos) |
| Decimales | Paquete **`decimal`**, guardado como `TEXT` en SQLite | Precisión exacta para dinero y para cantidades de cripto (R-82) |
| Estado | **Riverpod** | Providers derivados para posiciones y totales, fácil de testear |
| Red | `http` / `dio` | Un adaptador por proveedor |
| Secretos | `flutter_secure_storage` | Las API keys van al Keychain (R-04) |
| Gráficos | `fl_chart` | Gráfico de distribución (allocation) |

## 2. Modelo de datos

```
portfolio ──< movement >── asset ──1 price_quote
                                    fx_rate   setting
```

### `portfolio`
| Campo | Tipo | Nota |
|---|---|---|
| id | int PK | |
| name | text | |
| archived_at | datetime? | Archivar no borra el historial |
| created_at | datetime | |

### `asset`
| Campo | Tipo | Nota |
|---|---|---|
| id | int PK | |
| market | enum `US` · `BVL` · `CRYPTO` | |
| symbol | text | VOO, BAPC1, BTC |
| name | text | |
| kind | enum `STOCK` · `ETF` · `CRYPTO` · `OTHER` | |
| currency | text | Moneda de cotización: USD o PEN |
| provider_ref | text? | ID en la API. Por ejemplo, CoinGecko usa `bitcoin` |
| is_manual | bool | Se dio de alta a mano y su precio también se ingresa a mano |
| | | **UNIQUE (market, symbol)** |

### `movement`
Es la tabla central: todo lo que pasa en un portafolio es un movimiento.

| Campo | Tipo | Usado en |
|---|---|---|
| id | int PK | |
| portfolio_id | FK | todos |
| type | enum (ver abajo) | todos |
| occurred_at | datetime | todos |
| asset_id | FK? | BUY, SELL, DIVIDEND |
| quantity | decimal? | BUY, SELL |
| unit_price | decimal? | BUY, SELL |
| fee | decimal (0) | BUY, SELL, y opcional en DEPOSIT y WITHDRAWAL |
| currency | text | todos (moneda del movimiento) |
| amount | decimal? | DEPOSIT, WITHDRAWAL, DIVIDEND (neto), FX (lo que sale) |
| tax_withheld | decimal? | DIVIDEND |
| counter_currency | text? | FX (moneda que entra) |
| counter_amount | decimal? | FX (monto que entra) |
| note | text? | todos |
| created_at / updated_at | datetime | |

**Tipos y su efecto en el cash.** El cash nunca se guarda: se calcula sumando estos efectos.

| type | Efecto en el cash |
|---|---|
| `DEPOSIT` | + amount |
| `WITHDRAWAL` | − amount |
| `BUY` | − (quantity × unit_price + fee) |
| `SELL` | + (quantity × unit_price − fee) |
| `DIVIDEND` | + amount (neto). El bruto se calcula como amount + tax_withheld |
| `FX_EXCHANGE` | − amount en currency, + counter_amount en counter_currency |

En compras y ventas, si el usuario ingresa el monto total, el formulario calcula `unit_price` = total / cantidad antes de guardar (R-46). La comisión se registra en la misma moneda que la operación.

### `price_quote`
Es la caché del último precio, con una fila por activo.

| Campo | Tipo |
|---|---|
| asset_id | PK / FK |
| price | decimal |
| previous_close | decimal? |
| quoted_at | datetime (hora del dato según el proveedor) |
| fetched_at | datetime (hora en que lo pidió la app) |
| source | enum `API` · `MANUAL` |

### `price_point`
Historial de precios para los gráficos. Lo guarda la app en cada refresco (como máximo un punto cada 2 min por activo) y, para cripto, se completa una vez con el historial de CoinGecko. Al abrir la app se compacta: un punto por hora después de 2 días y uno por día después de 60.

| Campo | Tipo |
|---|---|
| asset_id | FK |
| at | datetime |
| price | decimal |
| | PK (asset_id, at) |

### `fx_rate`
| Campo | Tipo | Nota |
|---|---|---|
| base / quote | text | USD / PEN |
| rate_date | date | Fecha del dato en el BCRP |
| rate | decimal | |
| source | enum `BCRP` · `MANUAL` | |
| fetched_at | datetime | |
| | | PK (base, quote, rate_date) |

### `watchlist`
Los favoritos (R-34, D-12): activos que se siguen sin tenerlos.

| Campo | Tipo | Nota |
|---|---|---|
| asset_id | FK → asset | PK |
| added_at | datetime | La lista se ordena por este campo |

Los activos de esta tabla entran, junto con los que tienen movimientos, en el refresco de precios, el historial de Massive y los logos.

### `setting`
Tabla clave-valor con: `display_currency`, `auto_refresh`, `fx_last_auto_fetch_date`, etc. Las API keys **no** van aquí: se guardan en el almacenamiento seguro.

## 3. Reglas de cálculo

Este es el núcleo de la app. Son funciones puras en Dart, sin dependencias de la UI ni de la base de datos, y con tests unitarios.

### Posición de un activo en un portafolio
Se recorren los movimientos del activo ordenados por `occurred_at` y luego por `id`:

```
BUY:   qty  += q
       cost += q × p + fee
SELL:  avg       = cost / qty               # costo promedio vigente a esa fecha
       realized += (q × p − fee) − q × avg
       cost     -= q × avg
       qty      -= q
```

- **Costo promedio:** cost / qty.
- **P&L no realizado:** qty × precio actual − cost.
- **Ganancias totales (rendimiento total):** P&L no realizado + P&L realizado + dividendos netos. El impuesto retenido no cuenta, porque nunca entró al portafolio. El % es sobre el total invertido (la suma de todas las compras con su comisión).
- **Variación del día:** qty × (precio − previous_close). El rango 1D ("Hoy") compara cada activo con el cierre anterior a la última sesión que ya abrió: durante o después de la sesión del martes, el cierre del lunes; el fin de semana, el del jueves, para que siga viéndose la variación del viernes. En cripto, 24 h atrás. El gráfico de un portafolio empieza en el cierre más antiguo de los mercados que tiene.
- **Precios por unidad:** en cripto se muestran con hasta 8 decimales (mínimo 2); en el resto, con 2. Los totales siempre con 2.
- **% informativo de cada compra (R-49):** (q × precio actual) − (q × p + fee), dividido por (q × p + fee). Solo se muestra en el detalle del activo y nunca entra en los totales.

### Validaciones
- No se permite vender más de lo que se tiene **a la fecha de la venta**. Al editar o borrar cualquier movimiento se vuelve a recalcular todo el historial del activo, y si en algún punto la cantidad queda negativa, el cambio se rechaza con un mensaje que explica el motivo.
- Si el cash de alguna moneda queda negativo se muestra un aviso, pero no se bloquea el cambio (R-25).

### Historial y cambio del encabezado
- El valor de un portafolio en un momento t es: Σ (cantidad que se tenía en t × precio en t) + cash en t. El precio en t es el último `price_point` anterior a t. Antes del primer punto se usa el precio de la última compra o venta, que es real. Una compra a $0 (un regalo o una recompensa) no cuenta como precio. Cada cotización guarda también su cierre anterior como `price_point`, fechado en el cierre de la sesión previa (24 h antes en cripto). Así la variación del día es correcta desde la primera actualización, aunque la app no haya guardado un día entero de precios. Con la key de Massive, además, se guardan los cierres diarios de 2 años (fechados al cierre de cada sesión) y los precios por hora de la última semana dentro de la sesión regular.
- Cada fila de la lista de posiciones muestra el ticker, "cantidad | precio", el valor de mercado en USD y, debajo, un monto y un % ("+713.20  −20.10%"). En 1D, 1W, 1M, YTD y 1Y (todos igual): el **%** es lo que se movió la acción en el rango (precio actual contra el precio al inicio; en "1D", contra el cierre anterior de su mercado) y el **monto** es lo que ganó o perdió la posición en el rango: valor actual − valor al inicio − compras del rango + ventas del rango + dividendos netos cobrados en el rango (las comisiones cuentan como costo). Una compra hecha dentro del rango cuenta desde su propio precio, así que los dos pueden tener signo distinto: si la acción cayó 20 % en el año pero se compró en el punto bajo, YTD muestra −20 % y un monto positivo. Cada uno lleva su color. Los dividendos importan sobre todo en fondos como SGOV, cuyo precio casi no se mueve y reparte su rendimiento. En "ALL", el monto es la ganancia contra el costo promedio ponderado con comisiones (el P&L no realizado) más todos los dividendos netos cobrados, y el % es ese monto sobre el costo. Este monto por fila es informativo: los totales y reportes (P&L no realizado, realizado y dividendos) siguen separados y con costo promedio.
- El cambio del encabezado en un rango resta los depósitos y retiros de ese rango: cambio = (valor final − valor inicial) − (flujos netos del rango). El % se calcula sobre el valor inicial más lo depositado. Un cambio de moneda no es un flujo.

### Consolidado (todos los portafolios)
- Cantidad y costo de un activo: la suma de lo que hay en cada portafolio. El costo promedio consolidado es la suma de los costos dividida por la suma de las cantidades.
- P&L realizado: la suma de lo realizado en cada portafolio, calculado con el promedio propio de cada uno.

### Conversión de moneda (R-09)
- En la v1 todos los montos se convierten con el **tipo de cambio más reciente**, tanto los valores actuales como los costos históricos. Es simple y coherente, pero no refleja el tipo de cambio que hubo en cada fecha. Si más adelante hace falta, se puede pasar a usar el tipo de cambio de la fecha de cada movimiento.

## 4. Proveedores de datos

```
abstract class QuoteProvider {
  Market get market;
  Future<List<AssetQuote>> search(String q);                // implementado
  Future<Map<AssetId, Quote>> quotes(List<Asset> assets);   // batch, pendiente
}
```

La búsqueda solo devuelve resultados con precio: Finnhub cotiza los primeros 6 resultados (1 request por símbolo, en caché 60 s), CoinGecko cotiza todos los resultados en 1 request y la BVL trae el precio en el mismo listado (el último del día o, si no hubo negociación, el cierre anterior).

| Adaptador | Mercado | Notas |
|---|---|---|
| `FinnhubProvider` | US | Un request por símbolo. Respeta ~60 req/min con una cola |
| `BvlProvider` | BVL | 1 POST trae todo el mercado, que se filtra de forma local. Si falla, se usa la caché |
| `CoinGeckoProvider` | CRYPTO | `simple/price` con todos los ids en 1 request |
| `BcrpFxProvider` | FX | Serie `PD04640PD`. Se ignoran los valores `"n.d."` y se toma el último disponible |

**Programación de las actualizaciones:**
- **Precios:** mientras la app está en primer plano se usa un `Timer` de 60 s (se pausa con `AppLifecycleState.paused`). En cada ciclo solo se piden los mercados que están abiertos. También hay pull-to-refresh y un botón de refresco.
- **Tipo de cambio:** al abrir la app, si `fx_last_auto_fetch_date` ya es hoy, no se hace nada; si no, se consulta. También hay un botón manual.

## 5. Pantallas

La navegación es una tab bar inferior con 4 pestañas y un botón **+** global para registrar operaciones.

```
[ Resumen ]  [ Portafolios ]  [ Favoritos ]  [ Ajustes ]       (+)
```

1. **Resumen (consolidado)**
   - Encabezado: valor total, selector de moneda USD/PEN, variación del día y P&L total.
   - Tarjetas: cash por moneda, invertido, P&L realizado y dividendos netos.
   - Gráfico de distribución (por activo, tipo o mercado).
   - Lista de posiciones consolidadas: al tocar una se abre el detalle del activo.
   - Pie de pantalla: "Precios 10:42 · TC 3.477 (02/12)" y el botón de refresco.

2. **Portafolios**: una lista con el valor y el P&L de cada portafolio, y la opción de crear uno nuevo. Al entrar a un portafolio se ven:
   - el mismo encabezado que en Resumen, filtrado a ese portafolio;
   - el segmento **Posiciones / Movimientos / Cash**:
     - *Cash:* saldo por moneda y los botones Depositar, Retirar y Cambiar moneda.
     - *Movimientos:* todo el historial, con filtros.
   - en el menú: renombrar y archivar.

   - **Movimientos** (R-24): se abre con el ícono de historial de la pantalla Portafolio y arranca en el portafolio seleccionado. Lista todas las compras, ventas, dividendos, depósitos, retiros y cambios, agrupados por mes, con chips de portafolio y de tipo (Todos · Compras · Ventas · Dividendos · Cash) y filtros de moneda, activo y fechas. Un cambio de moneda cuenta para sus dos monedas. Al tocar cualquier movimiento se abre su formulario ya lleno para editarlo o eliminarlo (R-43); lo mismo en la línea de tiempo del detalle de activo. Editar o eliminar se rechaza sin cambiar nada si deja alguna venta sin cantidad suficiente, incluso al mover una operación de portafolio.

3. **Detalle de activo** (dentro de un portafolio o consolidado): el resumen de la posición y la línea de tiempo de compras, ventas y dividendos, con el % de cada compra (R-48 y R-49). Tiene accesos directos a Comprar, Vender y Dividendo. Con pull-to-refresh se pide el precio de ese activo (aunque no se tenga) y, en segundo plano, se completa su historial (Massive para EE. UU., CoinGecko para cripto); el gráfico se actualiza al terminar.

4. **Registrar operación** (hoja modal que se abre desde **+** o desde el detalle):
   - Tipo: Compra · Venta · Dividendo · Depósito · Retiro · Cambio.
   - Portafolio, activo (abre Buscar) y fecha.
   - Compra o venta: cantidad, más **precio por unidad ⇄ monto total** (se llena uno y la app calcula el otro), más la comisión.
   - Dividendo: total bruto e impuesto, y la app calcula el neto (lo que entra al cash).
   - Antes de guardar se ve una **vista previa**: el total y cómo queda el cash después.

5. **Favoritos** (R-34, reemplaza a la pestaña Buscar): la lista de favoritos con el precio en la moneda del activo y la variación del día. La lupa abre el buscador (chips Todos · EE. UU. · BVL · Cripto) y el activo elegido se agrega a la lista. Al tocar un favorito se abre su detalle (consolidado); deslizarlo a la izquierda lo quita, con opción de deshacer. Pull-to-refresh actualiza los precios. El detalle de cualquier activo tiene una estrella para agregarlo o quitarlo. Al final del buscador queda pendiente la opción *"Agregar activo manual"* (R-33).

6. **Ajustes**:
   - API keys (Finnhub y CoinGecko).
   - Moneda de visualización y refresco automático.
   - Tipo de cambio: el valor actual y su fecha, más los botones **Actualizar** y **Editar manual**.
   - Portafolios archivados.
   - Datos: crear respaldo (JSON, D-11, guardado con el diálogo del sistema donde el usuario elija) y restaurar (elige el archivo, muestra su fecha y contenido, y pide confirmación porque reemplaza todo). Importar CSV de Delta. Exportar a CSV queda pendiente.

## 6. Alcance del MVP

**Fase 1 (MVP):**
- Portafolios.
- Cash: depósito, retiro y cambio de moneda.
- Compras, ventas y dividendos.
- Detalle de activo.
- Resumen consolidado y por portafolio.
- Precios de EE. UU., BVL y cripto, con refresco cada 60 s y manual.
- Tipo de cambio del BCRP.
- Exportar a CSV y respaldar la base de datos.

**Fase 2:**
- Gráfico de evolución con snapshots diarios.
- Importar desde CSV.
- DRIP.
- Transferencias entre portafolios.
- Android pulido.
- Tipo de cambio histórico por movimiento.

## 7. Preguntas abiertas

- **¿Comisión en otra moneda?** Se asume que la comisión está en la misma moneda que la operación. ¿Hay algún caso en que no sea así?
- **¿Vender cripto contra otra cripto** (BTC → ETH)? No entra en la v1: hoy solo hay operaciones contra USD o PEN.

### asset_logo (v2)

| Columna | Tipo | Nota |
|---|---|---|
| key | TEXT PK | `us:VOO`, `crypto:bitcoin` |
| bytes | BLOB NULL | NULL = no hay logo; se reintenta a los 30 días |
| on_dark | BOOL | logo claro sobre transparente: círculo oscuro (v3) |
| fetched_at | DATETIME | |
