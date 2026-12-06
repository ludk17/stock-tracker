# TODO

Pendientes y lo ya hecho. Los requerimientos formales están en `REQUIREMENTS.md` (R-xx).

## Pendiente

Lo pendiente está en los [issues de GitHub](https://github.com/ludk17/stock-tracker/issues):

- [ ] #1 Editar y borrar movimientos (R-43), incluidos los de cash.
- [ ] #2 Mostrar la nota del movimiento en la línea de tiempo del detalle.
- [ ] #3 Detalle de activo en PEN: decidir si también se muestra el equivalente en USD.
- [ ] #4 Pulir la pantalla Portafolio en el iPhone.
- [ ] #5 Editar, archivar y eliminar portafolios (R-10).
- [ ] #6 Moneda de visualización USD/PEN (R-09).
- [ ] #7 Alta manual de activos y precio manual (R-33).
- [ ] #8 Historial de movimientos con filtros (R-24).
- [ ] #9 Respaldo a demanda, restauración y exportar a CSV (R-80, R-03).
- [ ] #10 Pestaña Buscar: reusar el buscador de la lupa.
- [ ] #11 Avisar cuando un precio está desactualizado (R-61).
- [ ] #12 Feriados de EE. UU. y la BVL en `MarketHours`.
- [ ] #13 Respaldos diarios automáticos.
- [ ] #14 Lista de seguimiento (watchlist).
- [ ] #15 Android: la copia automática respalda las API keys y los cachés.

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
