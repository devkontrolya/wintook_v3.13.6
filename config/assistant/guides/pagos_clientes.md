---
key: pagos_clientes
title: Pagos del cliente con comprobante
areas: [service]
keywords: [pagos del cliente, pago de impuestos, linea de captura, comprobante, ya pague, subir comprobante, confirmar pago, regresar comprobante, pago vencido, fecha limite, recordatorio de pago, pagos de clientes, por revisar, contador, despacho, cuotas, derechos]
pages: [client_payments, organizations]
sources: [app/javascript/dashboard/views/clientPayments/*.vue, app/models/client_payment.rb, app/services/client_payments/*.rb, app/controllers/api/v1/accounts/client_payments_controller.rb, app/jobs/client_payments/daily_job.rb, app/views/public/client_portals/show.html.erb]
reviewed: 2026-11-30
---
## Para qué sirve
- Avisarle al cliente qué tiene que pagar (sus impuestos, cuotas, derechos) con su fecha límite y lo que necesita para pagarlo (línea de captura o un archivo).
- Que el cliente lo pague y te suba su comprobante desde su portal, y tú lo confirmes o se lo regreses.
- Requiere la capacidad «Pagos del cliente» (Ajustes › Tu empresa › Capacidades).

## Dónde está
- En la ficha de la organización, sección «Pagos del cliente»: registrar y ver los suyos.
- Ventas › «Pagos de clientes» ([[client_payments]]): los de todos, por pestaña «Por revisar», «Vencidos», «Pendientes» y «Confirmados».
- El cliente los ve en su portal (/cliente/…), en «Tus pagos».

## Cómo se hace
### Registrar un pago
1. Abre la ficha de la organización y en «Pagos del cliente» pulsa «Nuevo pago».
2. Escribe el «Concepto» (p. ej. Pago de impuestos de noviembre), el «Monto» si lo sabes y la «Fecha límite».
3. En «Indicaciones para el cliente» pon la línea de captura o cómo pagar; si tienes el formato, súbelo en «Archivo para el cliente».
4. Elige a quién se le pide (un contacto o la organización) y el «Responsable», y pulsa «Guardar».

### Confirmar o regresar el comprobante
1. Cuando el cliente pulsa «Ya pagué» con su comprobante, el pago queda «Por revisar» y al responsable le llega una tarea.
2. En Ventas › Pagos de clientes › «Por revisar» (o en la ficha) abre «Su comprobante».
3. Pulsa «Confirmar pago» o «Regresar comprobante» con el motivo (se le muestra en su portal y vuelve a pendiente).

## Reglas y límites
- Al cliente se le recuerda por su conversación 3 días antes y el día de la fecha límite, con la liga de su portal (en WhatsApp solo si la ventana de 24 h está abierta).
- «Vencido» es un pago pendiente con la fecha límite pasada.
- «Cancelar» lo deja fuera sin borrarlo; «Quitar» lo borra.

## Preguntas frecuentes
- ¿El cliente necesita usuario? No: entra con la liga de su portal.
- ¿Puedo pedirlo a un contacto sin organización? Sí por la API; en la pantalla se registran desde la ficha de la organización.
