---
key: tu_empresa
title: Tu empresa (sector y capacidades)
areas: [settings]
keywords: [modulos, modulo, modulo adicional, probar gratis, prueba, contratar, tu empresa, a que se dedica, sector, giro, giro de mi empresa, tipo de negocio, capacidades, prender, apagar, activar, desactivar, ocultar del menu, servicio tecnico, servicios profesionales, comercializacion, servicios con cita, taller, contratos, renovaciones, no encuentro mi negocio]
pages: [business_profile, company_voice]
sources: [app/javascript/dashboard/routes/dashboard/settings/businessProfile/BusinessProfile.vue, config/kontrolya/sectors.yml, config/kontrolya/capabilities.yml, config/kontrolya/modules.yml, app/controllers/api/v1/accounts/business_profiles_controller.rb]
reviewed: 2026-12-03
---
## Para qué sirve
- Decirle a Kontrolya a qué se dedica tu empresa (su sector) para que prenda lo que más te sirve y oculte lo que no usas.
- Prender o apagar cada parte de Kontrolya (las «capacidades»): taller, trabajo en campo, contratos, renovaciones, cobranza…
- Ahí también está «Cómo habla tu empresa» (datos del negocio y voz de los agentes).
- Y lo que antes era «Configuración de cuenta»: el nombre, el idioma, el dominio y correo de soporte, cuándo se resuelven solas las conversaciones, el ID de la cuenta, el logo y color de la marca, y el nombre del asistente.
- Es del Administrador.

## Dónde está
- Ajustes › «Tu empresa» ([[business_profile]]), con pestañas: «Datos» (la primera: nombre de la empresa, idioma, dominio, correo de soporte, «resolver automáticamente» después de N días, el ID de la cuenta y la versión; con su botón Guardar arriba a la derecha), «Marca» (logo y color), «A qué se dedica», «Capacidades», «Cómo habla tu empresa», «Uso interno» y «Asistente» (el nombre del asistente y los modelos de IA que usa cada parte).
- «Configuración de cuenta» ya no sale en el menú: su liga lleva a «Datos».
- Las plantillas de seguimiento están en Catálogos › «Plantillas de seguimiento» ([[follow_up_presets]]).
- «Cómo habla tu empresa» también sigue en Agentes IA ([[company_voice]]).

## Cómo se hace
### Elegir a qué se dedica tu empresa
1. Entra a Ajustes › Tu empresa › «A qué se dedica».
2. Elige tu sector: «General» (todo prendido), «Servicio técnico» (talleres, empresas de TI, servicio en campo), «Servicios profesionales» (contadores, despachos, consultoría), «Comercialización» o «Servicios con cita».
3. Arriba sale lo que trae ese sector («Se suma» en lo que aún no tenías). Las opcionales las puedes desmarcar; las «Siempre prendida en este sector» no.
4. Pulsa «Elegir este sector». Si ya tenías otro sector, lo que tenías prendido se queda; si no lo usas, apágalo en «Capacidades».

### Módulos (lo que se contrata aparte)
1. Ajustes › Tu empresa › «Módulos» (solo el Administrador de la cuenta). Tu plan incluye todo lo de «Incluidas para todos»; los módulos son paquetes que se contratan aparte: «Taller», «Servicio en campo», «Venta en ruta y reparto», «Despacho contable» y «Servicios profesionales».
2. Cada módulo dice para quién es, qué incluye y su estado: «Disponible», «En prueba hasta …», «Con licencia» (o «Con licencia hasta …»), «Apagado» o «Prueba terminada».
3. Para probarlo: «Probar 30 días» (una vez por módulo). Se prende al momento y sus opciones salen en el menú; al terminar se apaga solo y lo capturado se queda.
4. Para tenerlo: Kontrolya te da un código de activación (KYA-…). Escríbelo en «¿Tienes un código de Kontrolya?» y pulsa «Activar». El código sirve una sola vez y solo para tu cuenta; puede ser sin vencimiento o hasta una fecha (unos días antes de vencer avisa «Vence el …»).
5. Con licencia o en prueba, el Administrador lo prende o lo apaga con su casilla «Prendido / Apagado». Apagarlo oculta sus opciones a todo el equipo sin borrar nada; prenderlo las regresa.
6. Las capacidades de un módulo que no tienes salen en «Capacidades» con «Es parte del módulo …» y no se pueden prender hasta activarlo o probarlo.

### Prender o apagar una parte
1. Ajustes › Tu empresa › «Capacidades».
2. Primero vienen las «Incluidas para todos» (cotizaciones, agenda, cobranza, clientes, contratos, informes, eventos…): van prendidas en cualquier sector y no se apagan.
3. Abajo, en «Personaliza tu cuenta», están todas las demás: palomeadas las que tienes prendidas y con la etiqueta «De tu sector» las que trae tu sector. Marca o desmarca la que quieras.
4. Al prender una se prenden también las que necesita (dice «Necesita: …»). Las «Siempre prendidas en tu sector» no se apagan.
5. Si la cambiaste tú, puedes «Volver a lo de tu sector».

### Uso interno (las organizaciones que son tu empresa)
1. Ajustes › Tu empresa › «Uso interno». Busca la organización (tu empresa, una sucursal o un área; primero dala de alta en Clientes › Organizaciones) y elígela; con la ✕ la quitas.
2. Desde ese momento, en Clientes se ve con la etiqueta «Uso interno» y:
   - no cuenta en ventas, Mi negocio, cobranza, rentabilidad ni calificaciones;
   - a sus contactos (tus empleados) no les llegan campañas, no entran al embudo y los agentes listos no los atienden como prospectos o clientes;
   - con la capacidad «Taller de uso interno», sus equipos se atienden en el taller sin avisos al cliente, sin encuesta, y con lo gastado por equipo.

### Si tu negocio no aparece
- En «A qué se dedica», escribe en «¿No encuentras tu tipo de negocio?» y pulsa «Enviar a Kontrolya».

## Reglas y límites
- Apagar solo oculta: no se borra ningún dato. Al prenderla otra vez todo sigue ahí.
- Algunas partes las activa Kontrolya (dice «Se activa con Kontrolya»), por ejemplo Proyectos.
- Las cuentas de antes quedan en «General», con todo prendido como siempre, y con activos los módulos que ya usaban.
- Una cuenta nueva arranca solo con lo «Incluido para todos» (cotizaciones, agenda, cobranza, contratos, clientes, campañas, Dali…) para no llenarse de opciones. Arriba de Tu empresa sale «Todavía no eliges a qué se dedica tu empresa» con el botón «Elegir a qué se dedica»; al elegir el giro se prende lo suyo. También es un paso de Mi capacitación › Configura tu cuenta. Si quiere todo, puede elegir «General».

## Preguntas frecuentes
- Me preguntan por el taller, la venta en ruta o las obligaciones del despacho y no lo veo: es un módulo adicional. Míralo en Ajustes › Tu empresa › «Módulos»; el administrador puede probarlo gratis 30 días.
- ¿Por qué ya no veo «Agendar visitas» o «Equipos»? Revisa en Capacidades si «Servicio en campo» o «Equipos del cliente» están prendidos.
- ¿Cambiar de sector borra algo? No, solo cambia qué se ve.
- Entré por una liga y dice «Esta parte está apagada»: esa capacidad está apagada en Ajustes › Tu empresa › Capacidades. El administrador la prende con «Prenderla en Tu empresa»; nada se borró.
- ¿Por qué no puedo apagar Cobranza o Contratos? Son de las «Incluidas para todos»: van en cualquier sector.
- ¿Dónde quedó «Pagos de clientes»? En Ventas, junto a Cobranza.
