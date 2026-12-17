# Stocks Tracker: requerimientos (borrador v1)

App móvil de uso personal, hecha en Flutter, para registrar compras y ventas de acciones (EE. UU. y BVL) y criptos en varios portafolios, con cash en varias monedas y precios casi en tiempo real obtenidos de APIs gratuitas.

## 1. Alcance y restricciones

- **R-01** Es una app móvil en Flutter, con un único usuario y sin login ni nube. Todos los datos se guardan en el teléfono.
- **R-02** Solo tiene modo oscuro: no hay tema claro ni selector de tema.
- **R-03** Los datos se guardan en SQLite local. Se pueden respaldar a un archivo JSON (D-11), guardado donde el usuario elija, y restaurar desde ese respaldo. Exportar a CSV va aparte (R-80).
- **R-04** Las API keys de los proveedores de precios se ingresan en una pantalla de Ajustes y se guardan en almacenamiento seguro (Keychain en iOS, Keystore en Android). No van dentro del código.
- **R-05** Mercados de la v1: **EE. UU.** (acciones y ETF), **BVL** (Bolsa de Valores de Lima) y **cripto**.

## 2. Monedas

- **R-06** Monedas de la v1: **USD y PEN**. El modelo de datos tiene que permitir agregar más monedas sin cambiar el esquema.
- **R-07** Cada activo tiene su moneda de cotización (por ejemplo AAPL en USD, BTC en USD, y en la BVL hay valores en PEN y otros en USD).
- **R-08** Cada operación se registra en la moneda en que se hizo.
- **R-09** Las vistas que mezclan monedas (el consolidado y los totales de un portafolio) se muestran en una **moneda de visualización** elegible, USD o PEN. La conversión usa el tipo de cambio del día.

## 3. Portafolios

- **R-10** Crear, renombrar y archivar portafolios. Archivar no borra el historial.
- **R-11** Cada portafolio tiene su propio cash, sus posiciones y su historial.
- **R-12** Vista **consolidada** (todos los portafolios) y vista **por portafolio**.

## 4. Cash

- **R-20** Registrar depósitos (recargas) y retiros, con fecha, monto, moneda y una nota opcional.
- **R-21** Cada portafolio lleva un **saldo de cash por moneda**: puede tener USD y PEN a la vez.
- **R-22** El cash se calcula a partir de todos los movimientos (depósitos, retiros, compras, ventas, comisiones, dividendos netos y cambios de moneda). No se guarda como un saldo editable a mano.
- **R-23** Registrar un **cambio de moneda** dentro de un portafolio, por ejemplo vender PEN y recibir USD al tipo de cambio que te dieron.
- **R-24** Historial de todos los movimientos (operaciones y cash), del más reciente al más antiguo, con filtros por portafolio, tipo, moneda, activo y rango de fechas.
- **R-25** Avisar (sin bloquear) si una operación deja el cash en negativo.
- **R-26** *(Opcional)* Transferir cash entre portafolios.

## 5. Búsqueda de activos

- **R-30** Buscar por ticker o por nombre entre acciones y ETF de EE. UU., valores de la BVL y criptos.
- **R-31** El resultado muestra el ticker, el nombre, el tipo, el mercado, la moneda y el precio actual.
- **R-32** Los activos ya usados se guardan localmente.
- **R-33** Se puede dar de alta un activo a mano (ticker, nombre, mercado y moneda) cuando la API no lo encuentra. Es probable que haga falta para algunos valores de la BVL.
- **R-34** Favoritos: una lista de activos que no se tienen pero se quieren seguir, con su precio y la variación del día. Se agregan desde el buscador de la pestaña Favoritos o con la estrella del detalle de un activo, y se quitan con la estrella o deslizando la fila. Sus precios se refrescan igual que los de las posiciones (cada 60 s y a mano). Entran en el respaldo (D-12).

## 6. Operaciones

- **R-40** Registrar una **compra** con estos campos:
  - activo, portafolio, fecha y hora;
  - cantidad;
  - precio por unidad (cuánto costó cada acción);
  - comisión, ingresada aparte;
  - nota opcional.

  El total pagado se calcula como cantidad × precio + comisión.
- **R-41** Registrar una **venta** con los mismos campos. El total recibido se calcula como cantidad × precio − comisión. La venta genera P&L realizado.
- **R-42** Las cantidades admiten fracciones (las criptos necesitan 8 decimales o más).
- **R-43** Editar y borrar operaciones. Todo se recalcula.
- **R-44** El costo base de cada posición incluye las comisiones y se calcula por **costo promedio ponderado** (D-03).
- **R-45** Cada compra queda guardada como un registro propio y nunca se fusiona con otras. El costo promedio se calcula a partir de esos registros.
- **R-46** En compras y ventas se puede ingresar el **precio por unidad** o el **monto total**. La app calcula el valor que falte.
- **R-47** La venta se registra con la cantidad vendida, el monto y la comisión. El P&L realizado de la venta es lo recibido neto menos la cantidad vendida × el costo promedio vigente a la fecha de la venta.

## 6b. Detalle de activo (por ejemplo VOO)

- **R-48** Al entrar a un activo se ve primero el **resumen de la posición**:
  - cantidad total;
  - costo promedio y costo base total;
  - precio actual y valor de mercado;
  - P&L no realizado ($ y %);
  - P&L realizado acumulado;
  - dividendos netos acumulados.
- **R-49** Debajo va la **línea de tiempo de movimientos** del activo (compras, ventas y dividendos), ordenada por fecha con la más reciente primero. Cada fila muestra:
  - **Compra:** fecha, cantidad, precio, comisión, total pagado, y la ganancia o pérdida de esa compra frente al precio actual ($ y %, por ejemplo +10 %).
  - **Venta:** fecha, cantidad, monto recibido, comisión y P&L realizado ($ y %) calculado con el costo promedio.
  - **Dividendo:** fecha, bruto, impuesto y neto.
- **R-49b** La ganancia por compra es **solo informativa**. Los totales y los reportes siempre usan el costo promedio.

## 7. Dividendos

- **R-50** Registrar un dividendo con: activo, portafolio, fecha de pago, moneda, **total bruto** e **impuesto retenido**. El neto se calcula como bruto − impuesto (se guardan neto e impuesto).
- **R-51** El dividendo neto suma al cash del portafolio, en su moneda.
- **R-52** Ver los dividendos acumulados por activo, por portafolio y por año, mostrando bruto, impuesto y neto.
- **R-53** *(Opcional)* Marcar un dividendo como reinvertido (DRIP), lo que genera una compra asociada.

## 8. Precios y tipo de cambio

- **R-60** Mientras la app está abierta, los precios se refrescan automáticamente cada 60 s (se puede desactivar). Además hay un botón de refresco manual y gesto de pull-to-refresh.
- **R-61** Se muestra la hora de la última actualización y se avisa cuando un precio está desactualizado.
- **R-62** Cada mercado se consulta solo dentro de su horario: EE. UU. de 9:30 a 16:00 ET, la BVL en su propio horario y las criptos 24/7. Fuera de horario se usa el último cierre.
- **R-63** Se guarda en caché el último precio conocido, para que la app funcione sin red.
- **R-64** Las llamadas se agrupan en batch y se respetan los límites de cada proveedor.
- **R-65** Hay una interfaz común de proveedor de precios, con un adaptador por proveedor.
- **R-66** El tipo de cambio USD/PEN (SBS venta del BCRP) se actualiza de dos formas:
  - **Automática:** como máximo una vez al día, la primera vez que se abre la app ese día. Durante el resto del día no se vuelve a consultar.
  - **Manual:** con un botón de actualizar, en cualquier momento.

  No entra en el refresco de cada minuto. Se guarda con su fecha y se puede sobrescribir a mano.

### Fuentes candidatas (los límites y la cobertura hay que verificarlos antes de elegir)

| Mercado | Opción principal | Respaldo | Notas |
|---|---|---|---|
| EE. UU. | Finnhub (~60 req/min) | Twelve Data, Yahoo (no oficial) | Finnhub también ofrece búsqueda |
| Cripto | CoinGecko Demo (batch) | Binance public API | CoinGecko trae muchas monedas en 1 request |
| **BVL** | Endpoint público que usa la propia web de la BVL: `POST https://dataondemand.bvl.com.pe/v1/stock-quote/market` | Twelve Data (XLIM, fin de día), carga manual | ✅ Probado el 2026-12-04: **1 request trae todo el mercado** (nemónico, último, compra/venta, anterior, % de cambio, moneda S/ o US$, fecha). Es **no oficial y no está documentado**, así que puede cambiar sin aviso |
| USD/PEN | API del BCRP: `GET https://estadisticas.bcrp.gob.pe/estadisticas/series/api/{serie}/json/{desde}/{hasta}` | Carga manual | ✅ Probado: es oficial, gratis y sin key. Series: `PD04640PD` (SBS venta), `PD04639PD` (SBS compra), `PD04638PD` (interbancario venta). Publica con 1 o 2 días de retraso: los días sin dato vienen como `"n.d."` y se usa el último valor disponible |

**Notas sobre la BVL:**
- Como el endpoint no es oficial, el adaptador tiene que tolerar fallos: si falla, se muestra el último precio en caché y se ofrece la carga manual.
- Se puede consultar 1 vez por minuto (es un solo request) y solo dentro del horario de la BVL.
- El listado también incluye valores extranjeros que se negocian en la BVL (por ejemplo AAPL en US$). Hay que distinguirlos del mismo ticker en EE. UU.: un activo se identifica por **ticker + mercado**.
- El mismo endpoint podría servir para la búsqueda de valores de la BVL, filtrando el listado completo de forma local.

## 9. Vistas y métricas

- **R-70** Dashboard (consolidado o por portafolio) con: valor total, cash por moneda, monto invertido, P&L no realizado ($ y %), P&L realizado, dividendos netos y variación del día. Todo se muestra en la moneda de visualización.
- **R-71** Lista de posiciones con: activo, cantidad, costo promedio, precio actual, valor de mercado, P&L ($ y %), peso en el portafolio y variación del día.
- **R-72** Gráfico de distribución por activo, por tipo y por mercado.
- **R-73** *(Fase 2)* Evolución del valor en el tiempo, con snapshots diarios.

## 10. Datos

- **R-80** Exportar a CSV, en dos archivos:
  - **Movimientos:** las operaciones, el cash y los dividendos.
  - **Posiciones:** una foto de las posiciones al momento de exportar, del portafolio seleccionado o de todos. Hay una fila por activo y portafolio, con estas columnas: portafolio, tipo, mercado, ticker, moneda, cantidad, precio, fecha del precio, valor de mercado, costo promedio, costo total y P&L no realizado. Los montos van en la moneda del activo, y el valor de mercado se repite convertido a la moneda de visualización. El cash va como una fila por moneda y portafolio. Sirve para cuadrar contra el bróker y para la foto patrimonial de fin de año.
- **R-81** *(Fase 2)* Importar desde CSV.
- **R-82** Montos y cantidades con aritmética decimal exacta, nunca con double.

## Decisiones

| ID | Tema | Estado |
|---|---|---|
| D-01 | Stack | ✅ Flutter móvil, SQLite local *(paquete por definir; drift es buen candidato)* |
| D-02 | Monedas | ✅ USD + PEN, extensible a otras |
| D-03 | Método de costo base | ✅ Costo promedio ponderado para totales y reportes. Cada compra muestra además su propio % frente al precio actual |
| D-04 | Forma de ingresar una compra | ✅ Precio por unidad o monto total, más la comisión aparte |
| D-05 | Ventas en el MVP | ✅ Sí |
| D-06 | Mercados | ✅ EE. UU., BVL y cripto |
| D-07 | Plataformas | ✅ iOS y Android. **iOS primero** (es el que se prueba y se pule) |
| D-08 | Fuente de precios de la BVL | ✅ Endpoint de dataondemand.bvl.com.pe, con respaldo de carga manual |
| D-09 | Fuente del tipo de cambio | ✅ API del BCRP (SBS venta por defecto), con override manual |
| D-10 | Tipo de cambio por defecto | ✅ SBS venta (`PD04640PD`), consultado automáticamente en la primera apertura del día y luego solo de forma manual |
| D-11 | Formato del respaldo | ✅ JSON con los datos del usuario (portafolios, activos, movimientos, favoritos y ajustes que no son secretos), con montos como texto decimal exacto. Sin API keys ni cachés que se vuelven a descargar (precios, historial, logos, tipo de cambio). Restaurar reemplaza todo y no cambia nada si el archivo es inválido o deja una venta sin cantidad suficiente. El mismo formato servirá para los respaldos automáticos (#13) |
| D-12 | Favoritos | ✅ Una sola lista (sin listas con nombre), en la pestaña Favoritos, que reemplaza a la pestaña Buscar. La variación del día se calcula contra el cierre anterior, como el "1D" de las posiciones. Un respaldo de antes de los favoritos se restaura sin ellos |
