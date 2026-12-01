---
key: rentabilidad
title: Rentabilidad por cliente
areas: [reports]
keywords: [rentabilidad, rentabilidad por cliente, cuanto me deja un cliente, margen, perdida, clientes con perdida, iguala contra horas, costo por hora, horas dedicadas, ingreso por cliente, que clientes no son rentables]
pages: [profitability]
sources: [app/javascript/dashboard/views/profitability/Profitability.vue, app/services/profitability/report.rb, app/controllers/api/v1/accounts/profitability_controller.rb]
reviewed: 2026-11-29
---
## Para qué sirve
- Ver cuánto te deja cada cliente: lo que paga contra lo que te cuesta atenderlo, para saber a quién subirle la iguala.
- Requiere la capacidad «Rentabilidad por cliente» (Ajustes › Tu empresa › Capacidades).

## Dónde está
- Informes › «Rentabilidad» ([[profitability]]). La ven el Administrador y quien ve Informes.

## Cómo se hace
1. Elige «Desde» y «Hasta» (hasta 12 meses).
2. La primera vez, el Administrador pone el «Costo por hora de tu equipo» y pulsa «Guardar costo».
3. Pulsa el título de una columna para ordenar; los clientes con pérdida salen en rojo.

## Reglas y límites
- Ingreso = sus contratos activos llevados al mes (por cada mes del rango) + sus horas cobrables (si tienes «Horas cobrables»).
- Costo = todas las horas que se le dedicaron (tiempo de sus casos y actividad reportada sin caso) × costo por hora.
- Margen = ingreso − costo; el % es sobre el ingreso. Un cliente sin ingreso y con horas sale con pérdida.
