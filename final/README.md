# ConsorcioIA · Proyecto final 1.6.1

ConsorcioIA ayuda a la Administración a atender vecinos por Telegram y a coordinar acciones en Slack. Consulta reglamentos, tramita reclamos, reservas y comprobantes con control humano. La instancia es una demostración con dos edificios y bases separadas para operación, sesiones y trazabilidad.

> **Todos los derechos reservados.** Los workflows, los prompts del agente y del juez, el esquema de datos y la documentación son obra del autor y se publican **solo para la evaluación del curso**. Sin autorización escrita, no se permite copiarlos, importarlos en n8n, modificarlos ni usarlos, con o sin fines comerciales. Ver [LICENSE](../LICENSE).

## Arquitectura

```mermaid
flowchart LR
 T[Telegram] --> M[Manager]
 M --> J[Juez normal y liviano]
 M --> R[RAG y reglamento]
 M --> V[Voz]
 M --> W[Workers: reclamos, reservas, cobros y pedidos]
 W --> S[Slack por edificio]
 W --> A[(Airtable Principal)]
 M --> B[(Sesiones)]
 M --> L[Util Log] --> C[(Logs)]
 E[Casilla Gmail] --> A
 E --> S
 G[Formularios y Consejo] --> A
 G --> T
 P[Programados] --> A
 P --> S
 P --> T
 X[Prestadores de emergencia] --> T
 W --> X
 W --> AD[Adjuntos] --> S
 ER[Util Errores] --> S
 RT[Util Retención] --> C
```

El Manager genera `traceId` al inicio; cada worker lo propaga a Logs y a los mensajes correspondientes. No se guarda el archivo binario del vecino. Casilla, formularios y programados tienen entradas independientes.

## Workflows

| Workflow | Función | Etapa | Archivo |
|---|---|---|---|
| Consorcio Airtable M2 · reclamos | Registra y resuelve reclamos | E1–E10 / 08a–08e | [consorcio_airtable_m2_reclamos.json](workflows/consorcio_airtable_m2_reclamos.json) |
| Consorcio Airtable M2 · reservas | Verifica y registra reservas | E1–E10 / 08a–08e | [consorcio_airtable_m2_reservas.json](workflows/consorcio_airtable_m2_reservas.json) |
| Consorcio · Manager | Orquesta mensajes, seguridad, intención y HITL | E1–E10 / 08a–08e | [consorcio_manager.json](workflows/consorcio_manager.json) |
| Consorcio · E4 · Casilla de Administración | Clasifica correo, crea borrador y avisa | E1–E10 / 08a–08e | [consorcio_e4_casilla_de_administracion.json](workflows/consorcio_e4_casilla_de_administracion.json) |
| Consorcio · Tool · RAG | Consulta conocimiento con fuentes | E1–E10 / 08a–08e | [consorcio_tool_rag.json](workflows/consorcio_tool_rag.json) |
| Consorcio · Voz | Transcripción y respuesta de voz | E1–E10 / 08a–08e | [consorcio_voz.json](workflows/consorcio_voz.json) |
| Consorcio · Supervisor · Juez | Evalúa exactitud y decide corrección o escalamiento | E1–E10 / 08a–08e | [consorcio_supervisor_juez.json](workflows/consorcio_supervisor_juez.json) |
| Consorcio · QA A/B | Evaluación A/B congelada | E1–E10 / 08a–08e | [consorcio_qa_a_b.json](workflows/consorcio_qa_a_b.json) |
| Consorcio · Util · Log | Registra eventos en la base Logs | E1–E10 / 08a–08e | [consorcio_util_log.json](workflows/consorcio_util_log.json) |
| Consorcio · Worker · Cobranzas | Procesa comprobantes y acreditaciones | E1–E10 / 08a–08e | [consorcio_worker_cobranzas.json](workflows/consorcio_worker_cobranzas.json) |
| Consorcio · Util · Errores | Registra y avisa errores no controlados | E1–E10 / 08a–08e | [consorcio_util_errores.json](workflows/consorcio_util_errores.json) |
| Consorcio · Util · Retención | Retención de registros y control de cupos | E1–E10 / 08a–08e | [consorcio_util_retencion.json](workflows/consorcio_util_retencion.json) |
| Consorcio · Util · Adjuntos | Envía adjuntos a Slack | E1–E10 / 08a–08e | [consorcio_util_adjuntos.json](workflows/consorcio_util_adjuntos.json) |
| Consorcio · Util · Vencimiento de evidencia | Vence la espera de evidencias | E1–E10 / 08a–08e | [consorcio_util_vencimiento_de_evidencia.json](workflows/consorcio_util_vencimiento_de_evidencia.json) |
| Consorcio · Consejo · Voto | Registra votos individuales del Consejo | 08f / 1.4 | [consorcio_consejo_voto.json](workflows/consorcio_consejo_voto.json) |
| Consorcio · Gobierno · Formularios | Formularios de visitas, trabajos y presupuestos | 08f / 1.4 | [consorcio_gobierno_formularios.json](workflows/consorcio_gobierno_formularios.json) |
| Consorcio · Programados · Enviar aviso | Entrega avisos a destinatarios | 08g / 1.5 | [consorcio_programados_enviar_aviso.json](workflows/consorcio_programados_enviar_aviso.json) |
| Consorcio · Programados · Avisos | Programa y despacha avisos | 08g / 1.5 | [consorcio_programados_avisos.json](workflows/consorcio_programados_avisos.json) |
| Consorcio · Programados · Enviar reporte | Genera y entrega reportes | 08g / 1.5 | [consorcio_programados_enviar_reporte.json](workflows/consorcio_programados_enviar_reporte.json) |
| Consorcio · Gobierno · Traspaso | Genera informe de traspaso | 08g / 1.5 | [consorcio_gobierno_traspaso.json](workflows/consorcio_gobierno_traspaso.json) |
| Consorcio · Programados · Reportes | Programa y solicita reportes | 08g / 1.5 | [consorcio_programados_reportes.json](workflows/consorcio_programados_reportes.json) |
| Consorcio · Emergencias · Prestadores | Consulta al prestador de emergencia | 08h / 1.6 | [consorcio_emergencias_prestadores.json](workflows/consorcio_emergencias_prestadores.json) |
| Consorcio · Util · Emisor y teclados | Emite mensajes y teclados de Telegram | 08h / 1.6 | [consorcio_util_emisor_y_teclados.json](workflows/consorcio_util_emisor_y_teclados.json) |
| Consorcio · Worker · Pedidos | Registra y resuelve pedidos de acceso | 08h / 1.6 | [consorcio_worker_pedidos.json](workflows/consorcio_worker_pedidos.json) |

## Versiones

| Versión | Alcance |
|---|---|
| 1.0 | Agente, Manager, workers, HITL, memoria, Gmail, RAG, voz, juez, `traceId` y cobranzas. |
| 1.1 | Error Workflow, retención, upsert, arranque y robustez. |
| 1.2 | Varios edificios, canales, amenities, limpieza y deuda. |
| 1.3 | Motivos, evidencias, seguimiento, satisfacción y juez liviano. |
| 1.4 | Consejo, trabajos, visitas y presupuestos votados. |
| 1.5 | Avisos, reportes y traspaso. |
| 1.6 | Emergencias, prestadores, proveedores y pedidos de acceso. |
| 1.6.1 | Aviso global de Util Errores: campos técnicos y referencia de caso sin chat ID. Los carriles de error por nodo y las contingencias quedan pendientes para 2.0. |

## Instalación y datos

Los pasos de instalación se documentan para que el equipo docente pueda verificar el sistema durante la evaluación. No constituyen una licencia de uso: cualquier otro uso requiere autorización del autor (ver [LICENSE](../LICENSE)).

El [procedimiento manual de corte de acceso](docs/corte_de_acceso.md) describe cómo retirar el acceso de una Administración y revisar las esperas pendientes.

1. Crear las tres bases y tablas siguiendo [esquema.csv](airtable/esquema.csv); los marcadores de IDs de base, tabla, campo y canal son sintéticos. No contienen filas reales.
2. Crear credenciales de Airtable, Groq, Slack, Telegram, LlamaCloud, ElevenLabs, Gmail, Header Auth y **Formularios Administración** (Basic Auth). Volver a seleccionarlas en los nodos: los IDs se eliminaron.
3. Importar utilitarios primero; después workers, RAG, voz, juez y Consejo; luego Manager; finalmente formularios, Casilla y programados. Las exportaciones están inactivas y usan IDs sintéticos consistentes: si n8n reasigna IDs, corregir cada `Execute Workflow` y el Error Workflow antes de activar.
4. Configurar `WEBHOOK_URL` con el dominio público propio, `N8N_PROXY_HOPS=1`, binarios en memoria, scopes de Gmail `gmail.readonly` y `gmail.compose`, `PIPELINE_ID` de LlamaCloud y la voz de ElevenLabs. Completar los marcadores de Slack y Telegram en las credenciales y los nodos.
5. Revisar [arranque](arranque/): usa `%USERPROFILE%`, filtro local y dominio de ejemplo. Adaptar rutas, IDs importados y dominio; registrar el supervisor solo después de revisar su configuración. El webhook de Telegram usa un header secreto guardado en credenciales.
6. La base Principal contiene las tablas operativas; Sesiones contiene Consultas y Memoria; Logs almacena la trazabilidad. Separar accesos y proteger respaldos.

## Requisito → implementación

| Requisito | Dónde |
|---|---|
| E1–E3: agente, workers y memoria | Manager bloques A–H/M; workers de reclamos y reservas |
| E4: correo | Casilla E4 y borrador de Gmail |
| E5–E6: RAG y voz | Tool RAG y Voz |
| E7–E8: KPIs y supervisión | QA A/B y Supervisor Juez; observación para comprobantes y emergencias |
| E9–E10: trazabilidad y propuesta | Util Log, `traceId`, métricas y documentación |
| Final: seguridad, multi-edificio y HITL | Manager A-E/H, Slack por edificio, espera sin vencimiento administrativo |
| Final: errores y contingencias | Carriles de error y Util Errores; reintentos en lecturas de schedules |
| Final: seguimiento, gobierno y comunicación | `seguimiento_reclamo`, Gobierno, Consejo, Avisos y Reportes |
| Final: emergencias y servicios | Prestadores, proveedores y Pedidos |

### Criterios de aceptación del Final

1. Webhook inmediato y procesamiento en segundo plano: Manager `[A1]` y filtro local.
2. Supervisión de respuestas: Juez normal y, cuando corresponde, liviano. **Alcance real:** emergencias, comprobantes y consultas con plantillas tienen excepciones previstas; el juez no bloquea toda acción antes de registrarla.
3. Despacho externo: Telegram, Slack y borradores de Gmail.
4. Arquitectura modular: Manager, workers y utilitarios separados.
5. RAG: consulta con fuente y respuesta «No sé» cuando no hay cobertura.
6. Fallas y duplicados: upserts, claves naturales, carriles, Util Errores y descarte de eventos repetidos en la ventana disponible; queda riesgo de concurrencia.

### Entregables E1–E10

| Entregable | Implementación |
|---|---|
| E1 | Agente y herramientas en Manager. |
| E2 | Manager, workers y HITL Slack. |
| E3 | Memoria en Sesiones y resumen de conversación. |
| E4 | Casilla de Administración y borradores. |
| E5 | RAG y fuentes del reglamento. |
| E6 | Whisper y ElevenLabs para voz. |
| E7 | Línea de base, pruebas y métricas. |
| E8 | Juez, correcciones y escalamiento. |
| E9 | `traceId`, Util Log y gobernanza. |
| E10 | Arquitectura, costos y propuesta. |

## Pruebas del recorrido

| Caso | Evidencia / resultado |
|---|---|
| 1–3 | Consulta con fuente, voz y consulta sin cobertura. |
| 4–5 | Reclamo con foto, aprobación, satisfacción y seguimiento; categoría corregida en regresión. |
| 6–7 | SUM con limpieza confirmado; parrilla rechazada. El motivo de Slack se comunica al vecino. |
| 8–10 | Comprobante, emergencia con prestador y escalamiento rechazado. |
| 11–15 | Duplicado aislado, error forzado, aviso, reportes y borrador de correo. El aviso a Slack informa remitente y clasificación; el contenido se revisa en el borrador de Gmail. |
| 16–19 | Votación rechazada 1–1, estado agregado, proveedor y pedido aprobado con cargo. |

## Límites y mejoras

- Airtable Free: 1.000 llamadas por mes y 1.000 registros por base; el consumo viaja con la base. Paginación y reintentos también cuentan.
- Groq Free tiene límites por organización; evaluar pago por uso y límites de gasto. Gmail en modo Testing puede requerir reconexión.
- La PC y el supervisor local no reemplazan un servidor. Se usa un reglamento compartido entre edificios.
- La evidencia admite hasta tres fotos por ventana; no hay cascada automática de prestadores.
- La búsqueda de duplicados cubre los eventos recientes de 24 horas; el descarte emite solo un log.
- Las ampliaciones de producción, privacidad, múltiples consorcios y base propia corresponden al roadmap 2.x.

Las capturas se preparan por separado y se anonimizan antes de su publicación.
