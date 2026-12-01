---
key: obligaciones
title: Obligaciones de los clientes y documentos que mandan
areas: [service]
keywords: [obligaciones, calendario de obligaciones, declaraciones, declaracion mensual, isr, iva, diot, imss, infonavit, impuesto sobre nomina, contabilidad electronica, declaracion anual, contador, contadores, despacho contable, que vence esta semana, que me falta presentar, marcar hecha, no aplica, vencida, documentos del cliente, estados de cuenta, facturas, pedir documentos, documentos del mes, que documentos faltan, tipos de obligacion]
pages: [obligations_board, obligation_types, organizations]
sources: [app/javascript/dashboard/views/obligations/*.vue, app/services/obligations/*.rb, app/services/document_requests/*.rb, app/controllers/api/v1/accounts/obligations_controller.rb, app/controllers/api/v1/accounts/document_requests_controller.rb, app/jobs/obligations/daily_job.rb]
reviewed: 2026-11-30
---
## Para qué sirve
- Llevar el calendario de lo que presentas por cada cliente (declaraciones, DIOT, IMSS…) y ver de un vistazo qué está hecho, qué falta y qué ya venció.
- Pedirle al cliente cada mes los documentos que te manda (estados de cuenta, facturas, nómina) en su portal, con recordatorios.
- Pensado para despachos contables y de servicios profesionales. Se prende en Ajustes › Tu empresa › Capacidades: «Calendario de obligaciones» y «Documentos del cliente».

## Dónde está
- Clientes › «Obligaciones» ([[obligations_board]]): el tablero del mes y la pestaña «Documentos del mes».
- Catálogos › «Tipos de obligación» ([[obligation_types]]): qué obligaciones atiendes y cuándo vencen.
- En la ficha de cada organización: «Obligaciones y documentos».

## Cómo se hace
### Dar de alta tus obligaciones
1. Entra a Catálogos › Tipos de obligación.
2. En «Las comunes en México» palomea las que atiendes y pulsa «Agregar las elegidas» (o «Agregar todas»).
3. Revisa el día de cada una con el lápiz; por ejemplo, el impuesto sobre nómina cambia por estado.
4. Para una propia: «Nueva obligación», con cada cuánto vence (cada mes, cada 2 meses, cada 3 meses o cada año) y el día.

### Asignarlas a tus clientes
- En bloque: Clientes › Obligaciones › «Asignar a clientes»: elige obligaciones, clientes y responsable.
- Uno por uno: en la ficha de la organización, «Agregar obligación…» y su responsable.
- Si no eliges responsable, la atiende el responsable de la organización.

### Trabajar el mes
1. Clientes › Obligaciones muestra cada cliente con sus obligaciones del mes: Pendiente (amarillo), Vencida (rojo), Hecha (verde) y No aplica (gris).
2. Un clic en la celda la marca «Hecha» (otro clic la regresa a pendiente). Con «⋯» la dejas en «No aplica este mes».
3. Filtra por responsable arriba; cambia de mes con el selector.
4. Tres días antes de que venza algo pendiente, a su responsable le llega una tarea «Presentar …». Al marcar la obligación como hecha, esa tarea se cierra sola.

### Pedir documentos al cliente
1. En la ficha de la organización, «Documentos que nos manda» › «Agregar documento»: nombre, qué debe mandar, cada mes o una sola vez, a más tardar qué día y a qué contacto se le pide.
2. Cada mes Kontrolya abre un caso «Documentos de <mes>» con una tarea del cliente por documento; el cliente lo sube en su portal y le llegan los recordatorios de siempre.
3. En Clientes › Obligaciones › «Documentos del mes» ves qué mandó cada cliente y qué falta. «Pedir los del mes ahora» los pide sin esperar al proceso diario.

## Reglas y límites
- Las fechas de las obligaciones comunes son las generales; revísalas con tu despacho.
- Quien solo ve lo suyo, solo ve y marca las obligaciones que tiene a su cargo.
- Los tipos de obligación solo los cambia el Administrador.
- El aviso al cliente sale por su conversación si la ventana de WhatsApp está abierta; si no, mándale la liga de su portal.

## Preguntas frecuentes
- ¿Puedo preguntarle a Dali? Sí: «¿qué obligaciones vencen esta semana?» o «¿qué me falta presentar?».
- ¿Por qué no veo Obligaciones en el menú? Prende «Calendario de obligaciones» en Ajustes › Tu empresa › Capacidades.
