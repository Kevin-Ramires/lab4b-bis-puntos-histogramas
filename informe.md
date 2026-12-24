<style>
body { font-size: 11px; line-height: 1.3; }
h1 { font-size: 17px; margin: 0 0 2px; }
h2 { font-size: 13.5px; margin: 9px 0 3px; }
h3 { font-size: 12px; margin: 6px 0 2px; }
p { margin: 3px 0; }
table { font-size: 10.5px; }
th, td { padding: 1px 5px; }
</style>

# Informe — Puntos e histogramas: el piloto Express (Práctica 4b-bis)

**Para:** Gerencia de RetailAndina S.A. · **De:** Kevin Matías Chushig Ramírez, Equipo de BI · **Fecha:** 23/12/2026 · **Repositorio:** https://github.com/Kevin-Ramires/lab4b-bis-puntos-histogramas

**Resumen ejecutivo.** Las ventas diarias no siguen una sola distribución: forman dos grupos según el tipo de día, con medianas de 1.573,5 USD (laborable) y 2.470,5 USD (fin de semana), separadas por 897 USD. El promedio general, 1.868,3 USD, no representa bien a ninguno de los dos grupos, así que la planificación debería hacerse por tipo de día. Los días que se salen del patrón son el 15/11 en El Batán (320 USD), el 21/11 y el 01/11 en Samborondón (3.781 y 3.377 USD) y el laborable del 06/11 en Cumbayá (2.534 USD).

## 1. Datos, verificación y tabla resumen

Verificación: 120 registros = 4 tiendas × 30 días (24/10/2026–22/11/2026), con 80 días laborables y 40 de fin de semana, y 0 valores faltantes en las 7 columnas. Que todas las tiendas tengan la misma cobertura —los mismos 30 días, 20 laborables y 10 de fin de semana cada una— permite compararlas sin que la diferencia se deba a días distintos o a más fines de semana en una tienda.

| Tienda | n | Media (USD) | Mediana (USD) | Desv. est. (USD) | Mín. (USD) | Máx. (USD) |
|---|---:|---:|---:|---:|---:|---:|
| Samborondón | 30 | 2.115,3 | 1.858,0 | 547,5 | 1.566 | 3.781 |
| Cumbayá | 30 | 1.999,3 | 1.780,0 | 456,5 | 1.445 | 2.738 |
| El Inca | 30 | 1.789,0 | 1.589,5 | 440,4 | 1.274 | 2.558 |
| El Batán | 30 | 1.569,7 | 1.482,0 | 503,4 | 320 | 2.472 |

| Tipo de día | n | Media (USD) | Mediana (USD) | Desv. est. (USD) | Mín. (USD) | Máx. (USD) |
|---|---:|---:|---:|---:|---:|---:|
| Laborable | 80 | 1.583,1 | 1.573,5 | 242,7 | 1.025 | 2.534 |
| Fin de semana | 40 | 2.438,8 | 2.470,5 | 473,3 | 320 | 3.781 |
| **Todos** | **120** | **1.868,3** | **1.731,5** | **525,9** | **320** | **3.781** |

Samborondón tiene la mediana más alta (1.858 USD) y El Batán la más baja (1.482 USD), pero la separación entre tipos de día (897 USD) supera a la de tiendas. Frente a los extremos, la mediana es más estable que la media: en Samborondón la media la supera en 257,3 USD por sus dos días sobre 3.300 USD.

## 2. Gráfico de puntos

<p align="center">
<img src="figuras/puntos_ventas_tienda.png" width="42%">
<img src="figuras/puntos_ventas_tipo_dia.png" width="42%">
</p>

**Por tienda (izquierda).** En cada tienda los 30 días forman dos bandas —una entre unos 1.000 y 2.000 USD y otra entre 2.000 y 2.750 USD— con la mediana dentro de la banda baja, porque 20 de los 30 días son laborables; se separan el día de 320 USD en El Batán y los dos de Samborondón sobre 3.300 USD. Una barra de promedios escondería las dos bandas, la dispersión y los extremos.

**Por tipo de día (derecha).** Al colorear, las bandas se explican: los laborables se concentran entre 1.025 y 1.965 USD, salvo un día de 2.534 USD en Cumbayá, y los fines de semana entre 1.906 y 2.738 USD, salvo el mínimo de 320 USD y los dos máximos de Samborondón. Las bandas apenas se solapan, coherente con los 897 USD entre medianas.

## 3. Histogramas y elección de intervalos

<p align="center">
<img src="figuras/hist_bins10.png" width="42%">
<img src="figuras/hist_bins40.png" width="42%">
</p>

<p align="center">
<img src="figuras/hist_bins20.png" width="44%">
</p>

Los tres histogramas usan los mismos límites (320–3.781 USD) y el mismo eje, de 0 a 4.000 USD.

| Bins | Lectura | Problema |
|---:|---|---|
| 10 | Pico de 42 días entre 1.358 y 1.704 USD y segundo pico de 25 entre 2.396 y 2.742 USD, con valle de 11 | Ancho de 346,1 USD: forma demasiado gruesa, picos y valle poco definidos |
| 20 | Picos de 26 días entre 1.531 y 1.704 USD y de 15 entre 2.397 y 2.570.050 y 2.223 | 7 intervalos vacíos |
| 40 | Picos locales de 15, 13 y 13 días | Ancho de 86,5 USD con 17 intervalos vacíos |

**Bins elegidos: 20** (ancho 173,1 USD), porque es el único que muestra a la vez los dos picos (26 y 15 días) y el valle que los separa (4 días); con 10 el valle se rellena hasta 11 y con 40 la forma se fragmenta. En ese histograma la media (1.868,3 USD) queda 136,8 USD a la derecha de la mediana (1.731,5 USD) porque el grupo de fin de semana y los extremos altos la arrastran; la media cae en el valle entre los dos grupos y no representa a ninguno.

## 4. Histograma por tipo de día

<p align="center">
<img src="figuras/hist_por_tipo_dia.png" width="70%">
</p>

Por separado, cada grupo es aproximadamente unimodal: los laborables se concentran cerca de 1.573,5 USD con poca dispersión (desv. est. 242,7 USD) y un único día alto de 2.534 USD, y los fines de semana cerca de 2.470,5 USD con mayor dispersión (473,3 USD) y extremos en ambos lados. La bimodalidad del histograma general no es una propiedad de los días, sino el resultado de mezclar dos grupos separados por 897 USD: un histograma puede mezclar dos grupos, hay que separarlos antes de interpretar.

## 5. Días atípicos e interpretación para gerencia

| Fecha | Día | Tienda | Tipo de día | Ventas (USD) | Explicación plausible |
|---|---|---|---|---:|---|
| 15/11/2026 | Domingo | El Batán | Fin de semana | 320 | Cierre parcial, corte de servicio o error de registro |
| 21/11/2026 | Sábado | Samborondón | Fin de semana | 3.781 | Promoción, aniversario de tienda o evento local |
| 06/11/2026 | Viernes | Cumbayá | Laborable | 2.534 | Evento o promoción local; supera en 569 USD al siguiente laborable  |
| 01/11/2026 | Domingo | Samborondón | Fin de semana | 3.377 | Fin de semana largo por el feriado de Difuntos |

El día de Cumbayá muestra por qué importa el grupo: 2.534 USD sería normal en fin de semana (mediana 2.470,5 USD), pero es atípico entre laborables. Para escalar el formato, personal, inventario y metas deberían planificarse por tipo de día y no con el promedio general de 1.868 USD, y conviene verificar la causa de estos cuatro días antes de usarlos en proyecciones.

*Declaración de uso de IA: se usó Muse como apoyo para errores de código y estructura del informe.*
