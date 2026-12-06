# TODO

Pendientes e ideas. Los requerimientos formales están en `REQUIREMENTS.md` (R-xx).

## Ideas / a futuro

- [ ] **Logos de cada activo.** Mostrar el logo real en `AssetAvatar` en lugar de las iniciales. Hay que investigar las fuentes:
  - acciones de EE. UU.: Finnhub `stock/profile2` trae el campo `logo`;
  - cripto: CoinGecko trae `image` en `coins/markets`;
  - BVL: probablemente no hay fuente, así que se dejan las iniciales.

  Los logos se guardan en caché local y, si no hay logo, se muestran las iniciales.

## UI (pulido)

- [ ] Registrar operación: mostrar la nota en la línea de tiempo del detalle.
- [ ] Registrar operación: editar y borrar movimientos (R-43).
- [ ] Operaciones de cash: depósito, retiro y cambio de moneda (R-20 a R-23), en su propia pantalla.
- [ ] Detalle de activo: decidir si en un activo en PEN también se muestra el equivalente en USD.
- [ ] Pulir la pantalla Portafolio en el iPhone: espaciados, tamaños y alto del gráfico.

## Pendiente de la fase 1

- [ ] Editar y borrar movimientos (R-43), incluidos los de cash.
- [ ] Renombrar y archivar portafolios (R-10).
- [ ] Moneda de visualización USD/PEN (R-09). Hoy todo se muestra en USD.
- [ ] Alta manual de activos y precio manual (R-33), sobre todo para la BVL.
- [ ] Historial de movimientos con filtros (R-24), incluidos los de cash.
- [ ] Exportar a CSV y respaldar o restaurar la base (R-80, R-03).
- [ ] Pestaña **Buscar**: reusar el picker de la lupa (hoy sigue como placeholder).
- [ ] Avisar cuando un precio está desactualizado (R-61). Hoy se muestra la hora de actualización y los errores por mercado.
- [ ] Feriados de EE. UU. y la BVL en `MarketHours` (hoy solo fines de semana).

## Hecho

- [x] Historial real de acciones y ETF de EE. UU. con Massive (plan gratuito, key en Ajustes): 2 años diarios y la última semana por hora.

- [x] Logos reales: FMP para EE. UU., CoinGecko para cripto, guardados en la base; iniciales para la BVL.

- [x] Importar el CSV de Delta en un portafolio a elección (Principal por defecto), con verificación del cash contra Delta.

- [x] Datos reales, sin mock: SQLite (drift) con el portafolio "Principal" al iniciar; precios de Finnhub, BVL y CoinGecko con refresco de 60 s según el horario de cada mercado; tipo de cambio del BCRP una vez al día, más manual; depósito, retiro y cambio de moneda; gráficos construidos desde los precios guardados (cripto con historial de CoinGecko); el cambio del encabezado no cuenta los depósitos.

- [x] Búsqueda real en EE. UU. (Finnhub), BVL (dataondemand) y cripto (CoinGecko), con chips de mercado, avisos por mercado que falla y API keys en Ajustes (almacenamiento seguro).

- [x] Pantalla Portafolio (Todos y cada portafolio), gráfico con rangos y lista ordenada por valor.
- [x] Detalle de activo: precio con gráfico y rangos, "Tu posición" (costo promedio, ganancia realizada y no realizada, dividendos) y línea de tiempo de compras, ventas y dividendos. El motor de costo promedio es el real (`position_engine.dart`) y tiene tests.
- [x] Registrar compra, venta y dividendo:
  - se abre con el + flotante del detalle del activo, y ahí se elige Compra, Venta o Dividendo, con fecha y hora;
  - el precio se puede ingresar por unidad o como monto total, más la comisión;
  - antes de guardar muestra un resumen con el total, la ganancia realizada (costo promedio) y el cash después;
  - bloquea las sobreventas;
  - se guarda en la base de datos local.
- [x] Crear portafolio: chip + al final de los portafolios, nombre sin repetir, queda seleccionado y muestra un estado vacío.
- [x] Buscador (lupa) en Portafolio: busca cualquier activo y abre su detalle.
- [x] Divisor de la lista de activos más suave y de ancho completo, incluido debajo del avatar.
