## Análisis del TP5 — Métricas de Software, análisis estático y rendimiento DevOps

Fuentes: ICS2026_TP5.pdf (enunciado) y guia-tp5-metricas-software-v2.pdf (guía de implementación).

Contraste con el estado real del repo FT-Key/ICS_TPI2026 al 04/12/2026.

## 1. Resumen ejecutivo

El TP5 no pide escribir código de negocio: pide medir lo que ya construimos (TP2–TP4) y justificar mejoras. Son

cuatro entregables y tres ejes de medición:

| Eje | Qué se mide Herramienta | Fuente de datos |   |
| --- | --- | --- | --- |
| 1. | Complejidad (ciclomática y cognitiva), deuda técnica, SonarCloud + Coverlet | Código de |   |
| Producto | code smells, duplicación, cobertura compuesta (+ Roslyn) 2. Proceso Velocity, Lead Time del tablero, tiempo en Review/QA Trello (pestaña Actividad) | ICS_TPI2026_backend Sprints 1, 2 y 3 |   |
|   | 3. DORA Deployment Frequency, Change Lead Time, MTTR GitHub Actions | Historial de runs de CI y deploy |   |
|   | 4. Informe Matrices GQM, comparación, diagnóstico y plan PDCA — | Todo lo anterior |   |

Lo que ya tenemos (TP4) cubre una parte del Eje 1 y todo el insumo del Eje 3. Lo que falta es SonarCloud, los

analizadores Roslyn, el cálculo de procesos de Trello y el informe GQM/PDCA.

## 2. Entregables exigidos

- 1. Dashboard público de SonarCloud con métricas estáticas, code smells y cobertura de la API.

- 2. Tablero Trello actualizado (Sprint 4) con el historial de tarjetas del TP5 y capturas de velocidad, tiempos de ciclo y permanencia en revisión.

- 3. Registro de métricas DORA: tabla en el informe con DF, CLT y MTTR calculados desde GitHub Actions.

- 4. Informe Técnico Integrador (PDF) con: formulación GQM, análisis comparativo de resultados, diagnóstico de deuda técnica y propuesta de refactorización bajo ciclo PDCA.

## 3. Qué pide cada eje, con la fórmula

## Eje 1 — Calidad de producto

- Complejidad ciclomática (McCabe) y cognitiva: listar los 5 métodos/controladores más complejos y contrastar testeabilidad (caminos independientes, v(G) = E − N + 2P o decisiones + 1) contra dificultad de lectura (cognitiva).


- Deuda técnica y code smells: horas/días según el modelo SQALE de SonarCloud, y clasificación por severidad (Bloqueante, Crítica, Mayor).

- Duplicación: % de líneas duplicadas, tolerancia máxima sugerida 5 %.

- Cobertura compuesta: Coverage = (Líneas cubiertas + Condiciones cubiertas) / (Total líneas + Total condiciones) . No es la "line coverage" de Coverlet.

## Eje 2 — Calidad de proceso (Trello)

| Métrica | Fórmula | Umbral/interpretación |
| --- | --- | --- |
| Velocity | V_sprint = Σ SP de tarjetas en DONE cumpliendo DoD ; | Equipo maduro: variación < 15 % entre |
|   | Ratio = SP hechos / SP comprometidos en To Do × 100 | sprints consecutivos |
| Lead Time del | Fecha a Done − Fecha de creación en Backlog ; media y | Latencia organizacional |
| tablero mediana |   |   |
| Tiempo en | T_calidad = salida de QA − entrada a Code Review ; | > 40 % indica cuello de botella en |
| calidad | Ratio = T_calidad / Cycle Time × 100 | revisión/QA |

El enunciado pide promedio y mediana para Lead Time; la guía solo da la media. Hay que reportar las dos.

## Eje 3 — DORA (GitHub Actions)

| Métrica | Cálculo |   | Categorías |
| --- | --- | --- | --- |
| Deployment | Runs de deploy exitosos sobre | main / semanas | Elite: varios por día · High: 1/semana–1/mes · |
| Frequency |   |   | Medium/Low: < 1/mes |
| Change Lead Time Deploy exitoso − primer commit del PR; usar |   |   | Elite: < 1 h · High: 1 día–1 semana · Medium/Low: |
|   | mediana |   | > 1 mes |
| MTTR | Timestamp de pipeline verde restaurado − |   | Elite: < 1 h · High: < 1 día · Medium/Low: > 1 |
|   | timestamp de la falla original |   | semana |

La guía menciona "las cuatro métricas DORA" pero solo detalla tres (falta Change Failure Rate). El enunciado

exige tres. Calcular la cuarta es opcional y suma criterio.

## 4. Discrepancias cátedra vs. industria (la guía las destaca a propósito)

El informe tiene que mostrar que las entendimos, no solo copiar números. Las que conviene tratar

explícitamente:

- 1. ISO 9126 vs. ISO 25010. SWEBOK v3 usa 9126 (Analizabilidad, Cambiabilidad, Estabilidad, Testeabilidad); la industria usa 25010 (Modularidad, Reusabilidad, Analizabilidad, Modificabilidad, Testeabilidad). Se acepta cualquiera si justificamos el mapeo.

- 2. Ciclomática vs. cognitiva. Un switch de 10 casos: CC = 10, cognitiva = 1. Tres if anidados: CC = 4, cognitiva ≥ 6. Reportar ambas: ciclomática para esfuerzo de testing, cognitiva para mantenibilidad.

- 3. Cobertura de Coverlet vs. SonarCloud. Si Coverlet dice 80 % de líneas y Sonar 68 %, no es un error: faltan ramas else sin ejercitar.


- 4. Deuda técnica. Las horas de SonarCloud son una estimación paramétrica (SQALE), no horas reales de trabajo.

- 5. Lead Time. El del tablero (Backlog → Done) no es el Change Lead Time de DORA (primer commit → producción). Hay que calcular los dos y nombrarlos distinto.

## 5. Contraste con el estado actual del repo

## Lo que ya está a favor

- coverlet.collector 6.0.2 ya está en Dsw2025Tpi.Tests.Unit y Dsw2025Tpi.Tests.Integration .

- Suite de 107 tests y cobertura medida por capa en TP4 (informe, sección 7): Application 81,7 % de líneas con integración, OrdersManagementServices 97,9 %. Sirve de línea base para validar lo que reporte SonarCloud.

- Las migraciones ya se excluyen del cálculo de cobertura, igual que pide la guía ( **/Migrations/** ).

- CI con 8 checks obligatorios, deploy por workflow_run solo si CI de main pasa, y PR #48 con test en rojo ya documentado: material directo para DORA.

- Historial Git de 119 commits, PRs numerados y Trello con TP2–TP4 completos.

## Lo que falta o difiere de la guía

| Punto | Guía | Repo hoy | Acción |
| --- | --- | --- | --- |
| SonarCloud | Proyecto + token en secrets | No existe | Crear organización/proyecto, secret |
|   |   |   | SONAR_TOKEN |
| Formato de | OpenCover | TP4 mide en Cobertura XML | Configurar Format=opencover |
| cobertura | ( coverage.opencover.xml ) |   | para Sonar (o pasar |
|   |   |   | reportsPaths según formato) |
| Roslyn | EnableNETAnalyzers , | Sin configurar en .csproj | Agregar propiedades y paquete en |
|   | AnalysisLevel , AnalysisMode , |   | Dsw2025Tpi.Api y capas |
|   | Roslynator |   |   |
| Runner del | windows-latest + PowerShell | CI en ubuntu-latest y | Adaptar el job a bash/Linux, o usar |
| workflow |   | runner self-hosted Linux (WSL) | windows-latest solo para Sonar |
| JDK | 17 o 21 (el scanner lo necesita) | No instalado en CI | actions/setup-java en el job |
|   |   |   | de Sonar |
| Proyecto de | Todos los de test con coverlet | Dsw2025Tpi.Tests (21 tests) | Agregarlo, o la cobertura |
| tests de |   | sin coverlet.collector | compuesta los ignora |
| regresión |   |   |   |
| --no-build | dotnet test --no-build tras | CI de TP4 corre por capa con | Mantener consistencia: el job Sonar |
|   | dotnet build | filtros | debe correr los tres proyectos de |
|   |   |   | test |
| Trello Sprint 4 | Tarjetas del TP5 con capturas | Sin tarjetas TP5 | Crear épica/tarjetas TP5 y registrar |
|   |   |   | actividad |

Placeholders de la guía: el YAML de ejemplo trae /k:"IyCS-2026_ICS2026-backend" y /o:"iycs-

2026" . Son valores de ejemplo de la cátedra; hay que reemplazarlos por la project key y organization


## 6. Riesgos y puntos de atención

- 1. Token y permisos. Crear la organización y el proyecto en SonarCloud requiere cuenta con acceso al repo FT-Key/ICS_TPI2026 . Confirmar quién tiene permisos de admin en la organización GitHub antes de empezar (probable cuello de botella).

- 2. Visibilidad del repo. El plan gratuito de SonarCloud sirve para repos públicos; confirmar la visibilidad del repo.

- 3. PRs de ramas propias vs. forks. Los secrets no llegan a PRs desde forks; nuestras ramas son del mismo repo, así que no debería afectar.

- 4. Sumar un check más. Si Sonar se agrega como check requerido, hay que modificar el ruleset protect- main-development (hoy 8 checks, strict ). Decisión de equipo: conviene arrancarlo informativo y recién después volverlo obligatorio.

- 5. Tiempo de CI. El job de integración ya tarda ~7 min; ejecutar tests otra vez con cobertura para Sonar duplica carga. Alternativa: reusar los artifacts de cobertura del job existente en vez de re-ejecutar.

- 6. Cobertura compuesta distinta a la de TP4. Los números de SonarCloud van a diferir de los del informe TP4 (ramas incluidas, unión de unitarias e integración). Hay que explicar la diferencia, no ocultarla (es una discrepancia pedida por la guía).

- 7. Trello: Sprints 1 y 2. Los timestamps salen de la pestaña Actividad de cada tarjeta; si el tablero se reorganizó o hay tarjetas archivadas, parte del historial puede faltar. Empezar la extracción pronto para detectar huecos.

- 8. MTTR en nuestro caso. Los fallos deliberados (PR #48) ocurren en ramas de PR, no sobre main . La definición de DORA habla de producción/hosting. Hay que decidir y documentar si se cuentan fallos de CI en PR o solo los de main /deploy; recomendable reportar ambos por separado.

- 9. Muestra pequeña. Pocos despliegues y pocas fallas hacen que mediana y MTTR sean frágiles. Indicar explícitamente el tamaño de muestra (N) en cada cálculo.

- 10. Uso de IA. La guía propone usar un prompt con asistente de IA para configurar Coverlet y el pipeline. Si se hace, ajustar el resultado a nuestra estructura real (nombres de proyecto Dsw2025Tpi.* , runner Linux) y no pegar el YAML tal cual.

## 7. Matrices GQM a preparar (mínimo dos, según la guía)

## GQM 1 — Producto (la de la guía, adaptada)

| Nivel | Contenido |
| --- | --- |
| Goal | Mejorar mantenibilidad y testeabilidad del backend .NET. Objeto: Web API. Punto de vista: desarrolladores y |
|   | responsables de calidad. Contexto: e-commerce brownfield. |
| Questions Q1: ¿Qué controladores/servicios tienen complejidad lógica excesiva? Q2: ¿Qué parte del código crítico está |   |
| respaldada por tests? Q3 (sugerida): ¿Cuánta deuda y duplicación hay y dónde se concentra? |   |
| Metrics M1: CC ≤ 10 por método y cognitiva reportada. M2: cobertura de líneas y ramas ≥ 70 % en servicios críticos. M3: |   |
| duplicación ≤ 5 %, deuda técnica y ratio. |   |


## GQM 2 — Proceso y entrega (a definir por el equipo)

| Nivel | Contenido sugerido |
| --- | --- |
| Goal | Reducir la latencia del flujo de trabajo y aumentar la estabilidad de la entrega. |
| Questions ¿El equipo entrega de forma predecible? ¿Dónde se acumula la espera (Review/QA)? ¿Qué tan rápido llegan los |   |
|   | cambios a producción y qué tan rápido se recupera de fallas? |
| Metrics | Velocity y ratio de cumplimiento (variación < 15 %), Lead Time medio/mediano, ratio de calidad < 40 %, DF, CLT, |
| MTTR. |   |

## 8. Estructura propuesta del informe (PDF)

- 1. Portada e integrantes (reusar el formato del informe TP4).

- 2. Introducción y alcance. Marco teórico breve (control vs. predicción, directas vs. derivadas, ISO 9126/25010).

- 3. Matrices GQM (producto; proceso y entrega).

- 4. Eje 1: resultados de SonarCloud (top 5 por CC y cognitiva, deuda, smells por severidad, duplicación, cobertura compuesta) + enlace al dashboard.

- 5. Eje 2: Velocity por sprint, Lead Time (media y mediana), tiempo en Review/QA, con capturas de Trello.

- 6. Eje 3: tabla DORA con el N de cada cálculo y su categoría industrial.

- 7. Análisis comparativo y discrepancias (sección 4 de este documento): cobertura Coverlet vs. Sonar, ciclomática vs. cognitiva, lead time de tablero vs. DORA, deuda SQALE.

- 8. Diagnóstico de deuda técnica.

- 9. Plan de refactorización PDCA para los tres peores componentes: hallazgo (clase/método, valor, tipo de smell), impacto y riesgo, propuesta (patrón de diseño concreto), estimación en horas/SP.

- 10. Conclusiones y anexos (comandos, workflow, fórmulas).

## 9. Candidatos a "peores componentes" (hipótesis a validar con Sonar)

Basado en el informe TP4, no en una medición de complejidad. Son hipótesis, a confirmar con SonarCloud

antes de escribirlas en el informe:

- también el de más ramas. OrdersManagementServices : concentra stock, transacción y estados; es el servicio más cubierto pero

- OrderController y ProductsController : orquestación y validaciones en controladores.

- Riesgos conocidos ya documentados en TP4 (sección 11.2): decremento de stock sin token de concurrencia, ausencia de middleware global de excepciones, GET /api/orders que devuelve 204 vacío. Son candidatos naturales a la propuesta PDCA (por ejemplo RowVersion y middleware de excepciones).

## 10. Plan de trabajo sugerido (tarjetas tipo TP5-xx, Sprint 4)


| # | Tarjeta | Depende de | Notas |
| --- | --- | --- | --- |
| TP5- | Crear proyecto/organización SonarCloud y secret | Permisos de | Primero: bloquea al resto |
| 01 SONAR_TOKEN |   | admin |   |
| TP5- | Configurar Coverlet (OpenCover) en los 3 proyectos de | — | Incluye agregar coverlet.collector a |
| 02 | test y habilitar Roslyn en el backend |   | Dsw2025Tpi.Tests |
| TP5- | Workflow de análisis Sonar (adaptado a Linux/WSL, | 01, 02 | Informativo; no tocar el ruleset todavía |
| 03 reuso de cobertura) |   |   |   |
| TP5- | Extracción de métricas del Eje 1 y análisis de los 5 | 03 |   |
| 04 métodos más complejos |   |   |   |
| TP5- | Extracción y cálculo de métricas Trello (Sprints 1–3) | — | Se puede hacer en paralelo desde el día 1 |
| 05 |   |   |   |
| TP5- | Cálculo DORA desde GitHub Actions | — | Puede automatizarse con gh run |
| 06 |   |   | list / gh api |
| TP5- Matrices GQM y plan PDCA (3 componentes) |   | 04, 05, 06 |   |
| 07 |   |   |   |
| TP5- | Informe técnico integrador (PDF) | todas | Reusar pipeline de generación de PDF de |
| 08 |   | TP4 |   |
| TP5- (opcional) Ejecutar el refactor propuesto |   | 07 | El enunciado pide proponerlo, no |
| 09 |   |   | implementarlo |

Orden crítico: 01 → 02 → 03 → 04 en serie; 05 y 06 corren en paralelo desde ya. Las tarjetas se nombran con el

prefijo del tablero ( TP5-xx ) y las ramas siguen la convención del CI ( feat/ , docs/ , chore/ ...).

## 11. Preguntas abiertas para el equipo

- 1. ¿Quién tiene permisos de administración sobre la organización/repo para conectar SonarCloud?

- 2. ¿Se cuenta el MTTR sobre fallos en main /deploy o también sobre PRs? (recomiendo reportar ambos por separado)

- 3. ¿Sonar corre como check informativo o obligatorio en el ruleset?

- 4. ¿Se implementa algún refactor o solo se propone? (el enunciado solo exige la propuesta)

- 5. ¿Fecha de entrega del TP5? (el enunciado no la indica)

## 12. Checklist de entregables

- [x] Dashboard público de SonarCloud accesible por enlace — `https://sonarqube.us/dashboard?id=FT-Key_ICS_TPI2026` (PR #50 con Quality Gate OK)

- [x] Tablero Trello con tarjetas TP5 y capturas (velocity, ciclo, permanencia en revisión) — adjuntas en TP5-03, TP5-04, TP5-05, TP5-07 y TP5-09

- [x] Tabla DORA (DF, CLT, MTTR) con N y categorización

- [x] Informe PDF: GQM (≥ 2 matrices), comparativo, deuda técnica, plan PDCA de 3 componentes

- [x] Discrepancias cátedra vs. industria explicadas en el informe

- [x] Sin atribución a herramientas de IA en el informe (criterio del equipo)

## 13. Estado al cierre

- **Velocity de los cuatro sprints** (TP2 24 SP, TP3 17 SP, TP4 42/40 SP, TP5 29/29 SP): los SP se leen del `pluginData` de Scrum for Trello (`estimation`) y, si falta, de la etiqueta `SP N` (`scripts/metrics/trello.ps1`). Las 9 tarjetas del TP5 quedaron en `Done`, por lo que el Sprint 4 cierra al 100 %.
- **Datos del informe al 12/12/2026.** El análisis de producto usa la rama `development` (commit `5ac894a`, backend acotado: 1.612 ncloc, 18 issues, deuda 25 min); el snapshot de repositorio completo (5.250 ncloc, 23 issues) queda como contexto en la sección 6.6 del informe.
- **Desviación declarada en el proceso.** Las 9 tarjetas del TP5 se cerraron en bloque el 12/12 a las 00:09, sin pasar por `In Code Review` ni `In QA`, contra la regla del TP2. El informe la expone en la sección 4.5 y presenta el proceso sin ese cierre (Sprints 1–3) como lectura representativa: Lead Time 4,80 d y Review/QA 0,7 h. Los cortes quedan en `docs/metrics/trello.json` (`calidadConRevision`, `sinCierreEnBloque`).
- **CI de Sonar en verde.** El job `sonar-analysis` ejecuta `begin`/`build`/`end` desde `ICS_TPI2026_backend` (la carpeta con el `.sln`); antes fallaba con *"None of the analyzed projects have a valid ProjectGuid"*. Se quitaron `sonar.sources`/`sonar.tests`, que el scanner for .NET ignora.
