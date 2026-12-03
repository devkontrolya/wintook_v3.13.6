---
key: tu_empresa
title: Tu empresa (módulos y capacidades)
areas: [settings]
keywords: [modulos, modulo, prender modulo, apagar modulo, tu empresa, a que se dedica, sector, giro, giro de mi empresa, tipo de negocio, capacidades, prender, apagar, activar, desactivar, ocultar del menu, servicio tecnico, servicios profesionales, despacho contable, venta en ruta, taller, servicio en campo, contratos, renovaciones, no encuentro mi negocio]
pages: [business_profile, business_modules, company_voice]
sources: [app/javascript/dashboard/routes/dashboard/settings/businessProfile/BusinessProfile.vue, config/kontrolya/capabilities.yml, config/kontrolya/modules.yml, app/controllers/api/v1/accounts/business_profiles_controller.rb]
reviewed: 2026-12-03
---
## Para qué sirve
- Prender los módulos que usa tu empresa (taller, servicio en campo, venta en ruta, despacho contable, servicios profesionales) y ocultar lo que no usas.
- Prender o apagar cada parte de un módulo (las «capacidades»).
- Ahí también está «Cómo habla tu empresa» (datos del negocio y voz de los agentes).
- Y lo que antes era «Configuración de cuenta»: el nombre, el idioma, el dominio y correo de soporte, cuándo se resuelven solas las conversaciones, el ID de la cuenta, el logo y color de la marca, y el nombre del asistente.
- Es del Administrador.

## Dónde está
- Ajustes › «Tu empresa» ([[business_profile]]), con pestañas: «Datos» (la primera: nombre de la empresa, idioma, dominio, correo de soporte, «resolver automáticamente» después de N días, el ID de la cuenta y la versión; con su botón Guardar arriba a la derecha), «Marca» (logo y color), «Módulos» ([[business_modules]]), «Capacidades», «Cómo habla tu empresa», «Uso interno» y «Asistente Dali» (el nombre del asistente y los modelos de IA que usa cada parte).
- Ya no hay «A qué se dedica»: el giro ya no decide qué se ve; lo decide el Administrador en Módulos.
- «Configuración de cuenta» ya no sale en el menú: su liga lleva a «Datos».
- Las plantillas de seguimiento están en Catálogos › «Plantillas de seguimiento» ([[follow_up_presets]]).
- «Cómo habla tu empresa» también sigue en Agentes IA ([[company_voice]]).

## Cómo se hace
### Prender o apagar un módulo
1. Ajustes › Tu empresa › «Módulos» (solo el Administrador de la cuenta).
2. Todo lo de «Incluidas para todos» (cotizaciones, agenda, cobranza, contratos, renovaciones, clientes, campañas, Dali…) ya viene. Los módulos son paquetes para ciertos giros: «Taller», «Servicio en campo», «Venta en ruta y reparto», «Despacho contable» y «Servicios profesionales».
3. Cada módulo dice para quién es y qué incluye. Todos vienen prendidos: sus opciones aparecen en el menú para todo el equipo.
4. Desmarca la casilla «Prendido» de los que no usas para apagarlos: sus opciones se ocultan a todo el equipo, pero no se borra nada; al prenderlo otra vez todo sigue ahí.

### Prender o apagar una parte de un módulo
1. Ajustes › Tu empresa › «Capacidades».
2. Primero vienen las «Incluidas para todos»: van prendidas siempre y no se apagan.
3. Abajo, en «Personaliza tu cuenta», están las de los módulos. Marca o desmarca la que quieras.
4. Al prender una se prenden también las que necesita (dice «Necesita: …»).
5. Las de un módulo apagado dicen «Es parte del módulo …»: primero prende el módulo en «Módulos».

### Uso interno (las organizaciones que son tu empresa)
1. Ajustes › Tu empresa › «Uso interno». Busca la organización (tu empresa, una sucursal o un área; primero dala de alta en Clientes › Organizaciones) y elígela; con la ✕ la quitas.
2. Desde ese momento, en Clientes se ve con la etiqueta «Uso interno» y:
   - no cuenta en ventas, Mi negocio, cobranza, rentabilidad ni calificaciones;
   - a sus contactos (tus empleados) no les llegan campañas, no entran al embudo y los agentes listos no los atienden como prospectos o clientes;
   - con la capacidad «Taller de uso interno», sus equipos se atienden en el taller sin avisos al cliente, sin encuesta, y con lo gastado por equipo.

## Reglas y límites
- Apagar solo oculta: no se borra ningún dato. Al prenderlo otra vez todo sigue ahí.
- Algunas partes las activa Kontrolya (dice «Se activa con Kontrolya»), por ejemplo Proyectos.
- Las cuentas de antes se quedaron con lo que tenían prendido (los módulos que ya usaban, prendidos).
- Una cuenta nueva trae todos los módulos prendidos; el Administrador apaga los que no usa para que no salgan en el menú. Revisarlos es un paso de Mi capacitación › Configura tu cuenta.

## Preguntas frecuentes
- Me preguntan por el taller, la venta en ruta o las obligaciones del despacho y no lo veo: es un módulo y alguien lo apagó. El Administrador lo prende en Ajustes › Tu empresa › «Módulos».
- ¿Por qué ya no veo «Agendar visitas» o «Equipos»? Revisa en Módulos que «Servicio en campo» o «Taller» estén prendidos, y en Capacidades sus partes.
- ¿Dónde elijo a qué se dedica mi empresa? Ya no se elige: prende en «Módulos» lo que usas.
- Entré por una liga y dice «Esta parte está apagada»: esa capacidad o su módulo está apagado. El administrador lo prende en Ajustes › Tu empresa; nada se borró.
- ¿Por qué no puedo apagar Cobranza o Contratos? Son de las «Incluidas para todos»: van siempre.
- ¿Dónde quedó «Pagos de clientes»? En Ventas, junto a Cobranza.
