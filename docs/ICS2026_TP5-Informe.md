# TP N° 5 — Métricas de Software, Análisis Estático y Rendimiento DevOps

**Ingeniería y Calidad del Software — UTN FRT — Comisión 4K2 — Grupo N.º 5 — 2026**

- **Proyecto:** Plataforma E-commerce (API .NET 8 + React + SQL Server) — módulo de Órdenes
- **Repositorio:** https://github.com/FT-Key/ICS_TPI2026
- **Tablero Trello:** https://trello.com/b/0abRcoI7
- **Dashboard SonarQube Cloud:** https://sonarqube.us/dashboard?id=FT-Key_ICS_TPI2026
- **Fecha del corte de datos:** 11 de diciembre de 2026
- **Rama de este documento:** `feature/tp5-eje1-sonar` (PR #50)

**Integrantes**

| # | Integrante |
|---|---|
| 1 | Camila (Cami) |
| 2 | Franco Toledo |
| 3 | Juan Robles Reinoso |
| 4 | Julián Augusto Molicia |
| 5 | Sebastián Zelarayán |
| 6 | Vicente Chibilisco |

---

## Resumen ejecutivo

El sistema se midió en tres dimensiones con datos reproducibles: **producto** (SonarQube Cloud + Roslyn + Coverlet), **proceso** (historial del tablero Trello) y **entrega** (GitHub Actions). El backend .NET está **sano** en mantenibilidad (rating **A**, duplicación **0 %**, **0 bugs** en C#), con la complejidad concentrada en dos hotspots (`Seedwork` y `Program.Main`). La **cobertura compuesta** de las pruebas alcanza **71,9 %** (líneas 75,7 %, condiciones 57,6 %) y el servicio crítico de órdenes queda cubierto al **97,9 %**. En proceso, los Sprints 1 y 2 cerraron al **100 %** y el Sprint 3 al **95,2 %**; el Sprint 4 (TP5, **29 SP**) está en curso. El Lead Time del tablero es de **4,8 días** (mediana). En entrega, el pipeline es **elite en recuperación** (MTTR 29 min en producción, 16 min en PRs) y **high en frecuencia** (0,54 despliegues/semana), con Deployment Frequency, Change Lead Time de 1,45 h y un **20 % de despliegues fallidos**. El informe cierra con un plan PDCA sobre los tres componentes más complejos.

---

## Índice

1. [Introducción y alcance](#1-introducción-y-alcance)
2. [Marco metodológico GQM](#2-marco-metodológico-gqm)
3. [Eje 1 — Calidad de producto](#3-eje-1--calidad-de-producto)
4. [Eje 2 — Calidad de proceso](#4-eje-2--calidad-de-proceso)
5. [Eje 3 — Rendimiento de entrega DevOps (DORA)](#5-eje-3--rendimiento-de-entrega-devops-dora)
6. [Análisis comparativo y discrepancias](#6-análisis-comparativo-y-discrepancias)
7. [Diagnóstico de deuda técnica](#7-diagnóstico-de-deuda-técnica)
8. [Plan de refactorización y mejora continua (PDCA)](#8-plan-de-refactorización-y-mejora-continua-pdca)
9. [Conclusiones](#9-conclusiones)
10. [Anexos](#10-anexos)

---

## 1. Introducción y alcance

Este trabajo no agrega funcionalidad de negocio: **mide** lo construido en los TP2–TP4 y fundamenta, con evidencia cuantitativa, un plan de mejora. Se adoptan las tres dimensiones que pide el enunciado:

| Dimensión | Objeto medido | Instrumento | Fuente de datos |
|---|---|---|---|
| **Producto** (Eje 1) | Código fuente del backend .NET | SonarQube Cloud + Roslyn + Coverlet | API pública de SonarQube (`sonarqube.us`) y medidor `tools/CodeMetrics` |
| **Proceso** (Eje 2) | Flujo de trabajo del equipo | Historial del tablero | API REST de Trello (`scripts/metrics/trello.ps1`) |
| **Entrega DevOps** (Eje 3) | Pipeline de CI/CD | Historial de GitHub Actions | `gh api` (`scripts/metrics/dora.ps1`) |

### 1.1 Marco conceptual

- **Control vs. predicción.** Las métricas de *control* (tiempo de ciclo, deploys, fallos) monitorean desviaciones respecto del plan; las de *predicción* (complejidad, tamaño, acoplamiento) infieren atributos externos como mantenibilidad o confiabilidad. El TP5 usa ambas: Eje 2 y 3 son de control; Eje 1 es de predicción.
- **Atributos internos → calidad externa.** La comprensibilidad, testeabilidad y mantenibilidad no se miden directamente; se cuantifican por atributos internos (complejidad ciclomática, profundidad de herencia, duplicación) bajo la hipótesis de que valores desfavorables degradan la calidad externa (ISO/IEC 25010).
- **Medidas directas vs. derivadas.** Directas: LOC, número de issues, Story Points. Derivadas: cobertura porcentual, deuda técnica, Lead Time promedio, frecuencia de despliegue.
- **Mantenibilidad.** Se adopta la reestructuración de **ISO/IEC 25010** (Modularidad, Reusabilidad, Analizabilidad, Modificabilidad, Testeabilidad) y se justifica el mapeo con la nomenclatura clásica de **ISO/IEC 9126 / SWEBOK v3** (Analizabilidad, Cambiabilidad, Estabilidad, Testeabilidad) en la sección 6.

### 1.2 Alcance y limitaciones declaradas

- El análisis de producto se acota al **backend .NET** (`ICS_TPI2026_backend`). El frontend React, los workflows y el `Dockerfile` aparecen en el proyecto de Sonar porque el análisis recorre todo el repositorio; se separan explícitamente en la sección 7.
- La muestra DORA es **pequeña** (5 ejecuciones de despliegue). Toda métrica DORA informa su **N**; las medidas de tendencia usan **mediana**, robusta a valores atípicos.
- Los cuatro sprints (TP2–TP5) están estimados con **Scrum Poker**. La estimación se toma del `pluginData` de Trello (`estimation`) y, si falta, de la etiqueta `SP N`. El Sprint 4 (TP5) está **en curso** al cierre (29 SP comprometidos, 0 completados): su ratio de 0 % se lee como avance, no como desempeño final (sección 4.1).

---

## 2. Marco metodológico GQM

Se aplica **Goal–Question–Metric** (Basili & Rombach): ninguna métrica se recoge sin un objetivo explícito. Se definen dos matrices completas —una de producto y una de proceso/entrega—.

### 2.1 Matriz GQM 1 — Calidad de producto

| Nivel | Formulación |
|---|---|
| **Goal (conceptual)** | **Propósito:** mejorar la *mantenibilidad* y la *testeabilidad* del backend .NET. **Objeto:** código fuente de la Web API. **Punto de vista:** desarrolladores y responsables de calidad. **Contexto:** e-commerce brownfield, 4 incrementos previos. |
| **Questions (operacional)** | **Q1:** ¿Qué métodos o servicios presentan complejidad lógica que dificulta el mantenimiento? **Q2:** ¿En qué medida el código crítico está respaldado por pruebas automatizadas? **Q3:** ¿Cuánta deuda técnica y duplicación hay y dónde se concentra? |
| **Metrics (cuantitativo)** | **M1 (Q1):** Complejidad Ciclomática (McCabe) y Cognitiva por método. *Umbral:* CC ≤ 10 por método. **M2 (Q2):** cobertura de líneas, ramas y **compuesta**. *Umbral:* ≥ 70 % en servicios críticos. **M3 (Q3):** deuda SQALE (min), ratio de deuda, code smells por severidad y % de líneas duplicadas. *Umbral:* duplicación ≤ 5 %. |

### 2.2 Matriz GQM 2 — Calidad de proceso y entrega

| Nivel | Formulación |
|---|---|
| **Goal (conceptual)** | **Propósito:** reducir la latencia del flujo de trabajo y aumentar la previsibilidad y estabilidad de la entrega. **Objeto:** proceso ágil (Trello) y pipeline (GitHub Actions). **Punto de vista:** equipo y líder técnico. **Contexto:** equipo de 6 integrantes, sprints de 2 semanas. |
| **Questions (operacional)** | **Q1:** ¿El equipo entrega de forma predecible? **Q2:** ¿Dónde se acumula la espera (Review/QA)? **Q3:** ¿Con qué ritmo y velocidad llegan los cambios a producción y con qué rapidez se recupera el servicio? |
| **Metrics (cuantitativo)** | **M1 (Q1):** Velocity y ratio de cumplimiento por sprint. *Umbral:* variación < 15 % entre sprints. **M2 (Q2):** Lead Time del tablero (media y mediana) y ratio de tiempo en Review+QA. *Umbral:* ratio < 40 %. **M3 (Q3):** Deployment Frequency, Change Lead Time (mediana) y MTTR con su N; CFR como proxy de estabilidad. |

---

## 3. Eje 1 — Calidad de producto

### 3.1 Instrumentación en SonarQube Cloud

- **Instancia:** `https://sonarqube.us` (región **US** de SonarQube Cloud; *no* `sonarcloud.io`). Organización `ft-key`, proyecto `FT-Key_ICS_TPI2026`, visibilidad **pública**.
- **Enlace al dashboard público:** https://sonarqube.us/dashboard?id=FT-Key_ICS_TPI2026
- **Configuración versionada:** `sonar-project.properties` (project key, organización, host) y el job `sonar-analysis` de `.github/workflows/continuous-integration.yml`.
- **Cobertura:** `coverlet.runsettings` fuerza el formato **OpenCover** y `scripts/ci/run-dotnet-tests.sh` reutiliza la misma suite que los checks obligatorios del CI. El análisis corre en `ubuntu-latest` (JDK 21 + `dotnet-sonarscanner`), de modo que no depende del runner self-hosted de WSL.

![Dashboard de SonarQube Cloud: PR #50 con Quality Gate Passed](img/tp5/sonar-pr50.png)

El `begin`/`build`/`end` del scanner se ejecuta desde `ICS_TPI2026_backend`, la carpeta que contiene la solución: así el scanner for .NET asocia cada proyecto al análisis (sin esa condición falla con *"None of the analyzed projects have a valid ProjectGuid"*). Como el PR #50 solo agrega configuración de CI y documentación, Sonar informa **0 líneas nuevas**; las medidas de cobertura (**70,9 %**) y los ratings corresponden al código de backend analizado en la corrida.

Los valores de este informe corresponden al análisis estático del proyecto al 11/12/2026, con el job `sonar-analysis` en verde sobre el PR #50 (Quality Gate OK). La diferencia entre medir todo el repositorio y medir solo el backend se analiza como discrepancia metodológica en la sección 6.6.

### 3.2 Panorama del proyecto

| Métrica | Valor |
|---|---|
| Líneas de código (ncloc) | **5.250** |
| Archivos | 102 |
| Funciones | 325 |
| Complejidad ciclomática total | 694 |
| Complejidad cognitiva total | 457 |
| Deuda técnica (SQALE) | **42 min** |
| Ratio de deuda | 0,0 % |
| Duplicación de líneas | **0,0 %** (0 líneas, 0 bloques) |
| Mantenibilidad (rating) | **A** (1,0) |
| Confiabilidad (rating) | C (3,0) |
| Seguridad (rating) | E (5,0) |
| Issues abiertos | **23** (1 es falso positivo verificado, sección 3.4) |

Reparto por subsistema (ncloc y complejidad):

| Subsistema | ncloc | Complejidad CC | Complejidad cognitiva |
|---|---|---|---|
| Backend `ICS_TPI2026_backend` | **1.955** | 274 | 168 |
| ↳ `Dsw2025Tpi.Application` | 534 | 108 | 67 |
| ↳ `.../Application/Services` | 293 | 68 | 45 |
| ↳ `Dsw2025Tpi.Domain` | 186 | 65 | 4 |
| Frontend `ICS_TPI2026_frontend` | 2.387 | 295 | 117 |
| `runner.ps1` (script del runner) | 410 | 103 | 153 |

El backend concentra el **37 %** del código y el **39 %** de la complejidad ciclomática. Llama la atención que `runner.ps1` (410 líneas) tenga una complejidad cognitiva de 153, superior a la de todo el backend: es un script de infraestructura fuera del alcance del producto, pero se menciona porque distorsiona las métricas globales del repositorio.

### 3.3 Complejidad ciclomática y cognitiva — Top 5

SonarQube expone complejidad **por archivo**, no por método. Para cumplir el pedido de "los 5 métodos más complejos" se construyó un medidor Roslyn (`tools/CodeMetrics`) que calcula ambos valores por método sobre el código de producción (excluye tests por defecto): 64 archivos, **80 métodos de producción**, CC total 274, cognitiva total 174.

![Top 5 por complejidad (ciclomática vs. cognitiva)](img/tp5/complexity.png)

| # | Método | Archivo:línea | CC | Cognitiva | LOC |
|---|---|---|---|---|---|
| 1 | `Program.Main` | `Dsw2025Tpi.Api/Program.cs:25` | **18** | 21 | 251 |
| 2 | `DbContextExtensions.Seedwork` | `Dsw2025Tpi.Data/Helpers/DbContextExtensions.cs:9` | **15** | **35** | 87 |
| 3 | `ProductsManagementService.GetProducts` | `.../Services/ProducstManagementServices.cs:94` | **14** | 13 | 40 |
| 4 | `OrdersManagementService.GetAllOrders` | `.../Services/OrdersManagementServices.cs:35` | **13** | 14 | 48 |
| 5 | `OrdersController.AddOrder` | `Dsw2025Tpi.Api/Controllers/OrderController.cs:35` | **9** | 8 | 45 |

**Cuatro métodos superan el umbral de CC > 10** (el top 4). El orden por cada métrica difiere, y esa diferencia es el corazón del análisis:

- **Mayor CC (esfuerzo de testing):** `Program.Main` (18) y `Seedwork` (15) exigen el mayor número de caminos independientes para cubrirse; `Program.Main` combina arranque, migraciones, siembra, Swagger y middleware en 251 líneas.
- **Mayor complejidad cognitiva (dificultad de lectura):** `Seedwork` (35) es el peor del sistema pese a tener menos CC que `Program.Main`. Su siembra encadena condiciones por entidad en un único método, lo que rompe el flujo mental de lectura con más fuerza que la cantidad de ramas.
- **El contraste clásico:** un `switch` de 10 casos tendría CC = 10 y cognitiva = 1; tres `if` anidados tendrían CC = 4 y cognitiva ≥ 6. Por eso se reportan **ambas**: la ciclomática estima la **testeabilidad**, la cognitiva estima la **mantenibilidad/analizabilidad**.

### 3.4 Deuda técnica y code smells

La deuda SQALE total es **42 minutos** y el **ratio de deuda 0,0 %**. Los 23 issues abiertos se clasifican así (desglose exacto por severidad y tipo):

| Severidad | Total | Vulnerabilidades | Code smells | Bugs |
|---|---|---|---|---|
| BLOCKER | 5 | 5 | 0 | 0 |
| MAJOR | 17 | 6 | 9 | 2 |
| MINOR | 1 | 1 | 0 | 0 |
| **Total** | **23** | **12** | **9** | **2** |

**Recorte al backend .NET (lo que evalúa el Eje 1):** de los 23 issues, **7 están en el backend**, y **ninguno es un bug**:

| Regla | Tipo | Severidad | Archivo:línea | Descripción |
|---|---|---|---|---|
| `csharpsquid:S6966` | Code smell | MAJOR | `Program.cs:166,167,174,175,274` (×5) | "Await `MigrateAsync` / `EnsureCreatedAsync` / `RunAsync` en lugar de la versión síncrona" |
| `csharpsquid:S6781` | Vulnerabilidad | BLOCKER | `JwtTokenService.cs:29` | "Clave secreta JWT expuesta" — **falso positivo verificado (ver abajo)** |
| `docker:S6471` | Vulnerabilidad | MINOR | `Dockerfile:15` | La imagen corre como `root` por defecto |

> **Verificación del hallazgo S6781 (falso positivo).** La regla marca `JwtTokenService.cs:29` (`new SymmetricSecurityKey(...)`) como si la clave JWT estuviera *hardcodeada*. La inspección del código muestra lo contrario: el servicio lee la clave de la configuración (`jwtConfig["Key"]`, línea 26) y lanza excepción si falta, y el `appsettings.json` versionado **no define `Jwt:Key`** (se extrajo en la tarjeta AT-02, "Extraer secrets de appsettings.json"). Las únicas apariciones de `Jwt:Key` están en carpetas `bin/` locales que **no se versionan** (artefactos de build obsoletos). El analizador no puede seguir el flujo de datos a través de `IConfiguration` y asume un literal. **Conclusión: el hallazgo se descarta como falso positivo y no se cuenta como deuda del backend.**

Lectura: la deuda del backend es **baja**. Está limpio de bugs y de code smells graves; lo único accionable son los 5 code smells `S6966` (llamadas síncronas a métodos que tienen variante `async`) y el `Dockerfile` que corre como root. Los 16 issues restantes viven en la capa de entrega (`.github/workflows`: 10; `frontend`: 5; `scripts`: 1) y explican el rating de seguridad **E** del proyecto global, no la calidad del código .NET.

### 3.5 Duplicación de código

**0,0 %** de líneas duplicadas (0 líneas en 0 bloques), muy por debajo del umbral sugerido del **5 %**. La política de DRY del equipo (extracción de `MapToResponse`, `JwtTokenService`, validadores compartidos) se refleja en este resultado.

### 3.6 Cobertura de pruebas (compuesta)

El enunciado pide la **cobertura compuesta** de Sonar, que no es la cobertura de líneas de Coverlet:

```
Coverage = (Líneas cubiertas + Condiciones cubiertas) / (Total de líneas + Total de condiciones)
```

Se calculó sobre la **unión** de los reportes Cobertura de la suite completa (unitarias locales + integración + regresión del CI), excluyendo las migraciones de EF Core. Reportes versionados en `docs/metrics/coverage/` y cálculo reproducible en `scripts/metrics/coverage.mjs` (`docs/metrics/coverage.json`).

| Métrica | Cubierto / Total | % |
|---|---|---|
| Líneas | 681 / 900 | **75,7 %** |
| Condiciones (ramas) | 136 / 236 | **57,6 %** |
| **Cobertura compuesta** | **(681 + 136) / (900 + 236)** | **71,9 %** |

Desglose por ensamblado:

| Ensamblado | Líneas | Cobertura líneas | Ramas | Cobertura ramas | **Compuesta** |
|---|---|---|---|---|---|
| `Dsw2025Tpi.Domain` | 73 / 80 | 91,3 % | 4 / 8 | 50,0 % | **87,5 %** |
| `Dsw2025Tpi.Application` | 250 / 300 | 83,3 % | 94 / 130 | 72,3 % | **80,0 %** |
| `Dsw2025Tpi.Api` | 249 / 358 | 69,6 % | 33 / 62 | 53,2 % | **67,1 %** |
| `Dsw2025Tpi.Data` (sin migraciones) | 109 / 162 | 67,3 % | 5 / 36 | 13,9 % | **57,6 %** |

**Contraste con el dashboard.** La corrida del pipeline publicó en SonarQube Cloud el análisis del PR #50 con **Quality Gate OK**. Sobre ese análisis —acotado al **backend .NET**, que es el alcance del Eje 1— el servidor reporta cobertura **70,9 %** (líneas **78,3 %**, condiciones **45,0 %**), **0 bugs**, **0 vulnerabilidades**, **0 code smells** y duplicación **0 %**. Son coherentes con el cálculo local (71,9 %): la diferencia proviene de las **exclusiones de cobertura** que aplica Sonar (`Program.cs`, migraciones y proyectos de test), que quedan fuera del denominador. El inventario de 23 hallazgos de la sección 3.2 corresponde al proyecto completo (frontend y workflows incluidos); la comparación entre ambos alcances se detalla en la sección 6.6.

Lectura de los números:

- El servicio crítico (`OrdersManagementServices`, stock y transacción) queda cubierto al **97,9 %** de líneas por la integración, lo que satisface el umbral del GQM (≥ 70 % en servicios críticos).
- La **cobertura compuesta (71,9 %) es menor que la de líneas (75,7 %)** porque las **condiciones (57,6 %)** se cubren menos que las líneas: hay ramas `else` y ternarios donde los tests ejercitaron un solo camino. Esta es exactamente la diferencia que introduce Sonar respecto de Coverlet (sección 6.3).
- `Dsw2025Tpi.Data` tiene baja cobertura de ramas (13,9 %) porque sus *helpers* de siembra y el seeding por entorno no se ejercitan en todos sus caminos con SQLite.

---

## 4. Eje 2 — Calidad de proceso

Metodología: se extrajo el historial de **acciones** de cada una de las **144 tarjetas** del tablero vía API de Trello, incluyendo las transiciones entre listas (`listBefore` → `listAfter`) con su marca de tiempo. Los sprints se derivaron de las etiquetas de TP (`TP 2`→Sprint 1, `TP3`→Sprint 2, `TP4`→Sprint 3, `TP5`→Sprint 4). Como el tablero se creó copiando una plantilla, **22 tarjetas no tienen acción `createCard`**; en esos casos la fecha de creación se derivó del `ObjectId` de Trello (primeros 4 bytes = segundos Unix), técnica documentada en `scripts/metrics/trello.ps1`. Datos crudos: `docs/metrics/trello.json`.

> **Nota de integridad del tablero.** El tablero es copia de una plantilla y contiene **tarjetas duplicadas** (mismo título en dos o más listas). La métrica se calcula sobre la copia que está etiquetada con su TP; las copias sin etiqueta quedan fuera. Se verificó el conjunto del Sprint 1: son **9 tarjetas** con etiqueta `TP 2` (AT-01, AT-02, AT-03, AT-05, AT-06, AT-07, AT-08, AT-09, AT-10); AT-04 ("Suite de pruebas xUnit") pertenece al TP4 y no lleva `TP 2`, por lo que no integra el Sprint 1.

### 4.1 Velocity del equipo

Los Story Points provienen de la estimación **Scrum Poker** registrada en Trello (`pluginData` del plugin Scrum-for-Trello, campo `estimation`; si la tarjeta no lo tiene, se usa la etiqueta `SP N`). Cada TP del tablero se trata como un sprint.

![Velocity por sprint](img/tp5/velocity.png)

| Sprint | TP | Tarjetas | SP comprometidos | SP completados (Done) | Ratio de cumplimiento |
|---|---|---|---|---|---|
| Sprint 1 | TP2 | 9 | **24** | **24** | **100 %** |
| Sprint 2 | TP3 | 6 | **17** | **17** | **100 %** |
| Sprint 3 | TP4 | 14 | **42** | **40** | **95,2 %** |
| Sprint 4 | TP5 | 9 | **29** | **0** | en curso |

- **Sprints 1 y 2 (TP2 y TP3):** **24/24** y **17/17** SP completados (**100 %**). Todo el alcance planificado de ambos incrementos quedó en `Done`.
- **Sprint 3 (TP4):** **40 de 42 SP** completados (**95,2 %**). La única tarjeta pendiente es `[TP4-12] Runner self-hosted` (2 SP), que quedó en `Blocked`.
- **Sprint 4 (TP5):** **29 SP** comprometidos en 9 tarjetas, **0 completados** al cierre: es el sprint **en curso** y materializa el trabajo de este informe.
- **Previsibilidad (GQM M1, variación < 15 %):** con tres sprints cerrados la Velocity histórica es **24 → 17 → 40 SP**. La variación entre sprints consecutivos **supera el 15 %** (el alcance crece con cada TP), señal de que el equipo planifica por *alcance de entrega* y todavía no por capacidad estabilizada. Es una conclusión medible, no una limitación de datos.

### 4.2 Lead Time del tablero

Se midió **desde la creación de la tarjeta hasta su primera entrada a `Done`** sobre las tarjetas del equipo con Done calculable (**N = 26**):

![Lead Time por tarjeta](img/tp5/leadtime.png)

| Estimador | Horas | Días |
|---|---|---|
| Media | 131,1 h | **5,46 d** |
| **Mediana** | **115,3 h** | **4,80 d** |

La media (5,46 d) supera a la mediana (4,80 d), señal de una **cola derecha**: pocas tarjetas arrastradas elevan el promedio. La mediana es el indicador de latencia organizacional representativo.

### 4.3 Tiempo en columnas de calidad (Review & QA)

Tiempo de permanencia acumulado en `In Code Review` + `In QA` y su ratio sobre el cycle time (creación → Done), sobre **N = 26**:

![Permanencia en Review y QA](img/tp5/review-qa.png)

| Estimador | Valor |
|---|---|
| Horas totales en Review+QA — media | 25,3 h |
| Horas totales en Review+QA — **mediana** | **0,7 h** |
| Ratio sobre cycle time — media | **15,6 %** |
| Ratio sobre cycle time — mediana | 1,6 % |
| Tarjetas que superan el umbral 40 % | **3 de 26** |

**Lectura.** El ratio medio (**15,6 %**) está por debajo del umbral del 40 %: en promedio, la verificación no es el cuello de botella. La enorme brecha entre media (25,3 h) y mediana (0,7 h) indica que **la mayoría de las tarjetas pasan por revisión en minutos**, pero **unas pocas concentran esperas largas**:

| Tarjeta | Sprint | Lead Time | Review+QA | Ratio |
|---|---|---|---|---|
| `[AT-07] CartContext para unificar estado global` | 1 | 471,1 h | 455,9 h | **96,8 %** |
| `[TP4-12B] Configurar runner self-hosted en WSL` | 3 | 0,39 h | 0,38 h | **95,6 %** |
| `[TP4-10.1] Agregar prefijo test/ a las ramas` | 3 | 1,22 h | 1,02 h | **83,0 %** |
| `[AT-01] Corregir BOLA/IDOR en POST /api/orders` | 1 | 621,5 h | 306,1 h | 49,2 % |

Las tres primeras son **cuellos de botella puntuales**: la de AT-07 estuvo prácticamente todo su ciclo en revisión (tarjeta de deuda técnica de frontend que esperó mucho tiempo); las de TP4-12B y TP4-10.1 son tarjetas de infraestructura brevísimas donde el tiempo de QA pesa proporcionalmente sobre un ciclo de minutos. AT-01, aunque en 49,2 %, es la que más horas absolutas de revisión consumió (306 h) por ser la corrección de seguridad (BOLA/IDOR) más extensa.

> **Aclaración de definición.** Este *Lead Time del tablero* (Backlog → Done) **no** es el *Change Lead Time* de DORA (primer commit → producción). Ambos se calculan y se nombran distinto (sección 6.5).

### 4.4 Evidencias del tablero (Sprint 4)

Captura del tablero con la lista **Sprint 4** y las tarjetas del TP5 cargadas:

![Lista Sprint 4 con las tarjetas del TP5](img/tp5/board-sprint4.png)

El Sprint 4 se compone de 9 tarjetas `[TP5-01]` … `[TP5-09]` (29 SP) que cubren los tres ejes, el informe y el plan PDCA. Los gráficos de velocidad, Lead Time y permanencia en Review/QA de las secciones 4.1–4.3 son las capturas de las métricas del tablero.

Estado del tablero al cierre: la columna **Done** reúne las **28 tarjetas** de los TP2–TP4, todas con sus *checklists* completos. Cada captura de evidencia (complejidad, velocity, Lead Time, Review/QA, DORA y este informe) quedó además **adjunta a la tarjeta TP5 correspondiente** del tablero.

![Columna Done con las tarjetas completadas](img/tp5/board-done.png)

---

## 5. Eje 3 — Rendimiento de entrega DevOps (DORA)

Cálculo reproducible con `scripts/metrics/dora.ps1` (consume `gh api` sobre el repositorio). Datos crudos: `docs/metrics/dora.json`.

![Métricas DORA](img/tp5/dora.png)

| Métrica DORA | Valor medido | N | Categoría (tabla de la guía) |
|---|---|---|---|
| **Deployment Frequency** | **0,54 deploys/semana** (~2,3/mes; 0,90/sem en ventana activa) | 4 deploys exitosos / 5 totales | **High** (1/semana – 1/mes) |
| **Change Lead Time** (mediana) | **1,45 h** (media 7,02 h) | N = 4 | **Elite/High** (< 1 día; ver nota) |
| **Time to Restore — main** (mediana) | **0,49 h ≈ 29 min** | N = 1 | **Elite** (< 1 h) |
| **Time to Restore — PRs** (mediana) | **0,26 h ≈ 16 min** | N = 15 | **Elite** (< 1 h) |
| **CFR proxy** (despliegues fallidos) | **20,0 %** | 1 fallo / 5 deploys | Sin banda (proxy, ver nota) |

> **Sobre la categorización.** Se usa la tabla de la guía del TP5. **DF = 0,54/semana** cae en **High** porque la banda High va de *1 por semana a 1 por mes* (esto es, entre ~0,23 y 1 despliegue por semana). El script original clasificaba erróneamente como Medium porque exigía ≥ 1/semana para High; se corrigió. **CLT = 1,45 h** no entra en ninguna banda de la guía (Elite < 1 h; High = 1 día – 1 semana): es mejor que High (más rápido que un día) pero peor que Elite (más de una hora). Se reporta el valor y se lo ubica en el **límite Elite/High** (< 1 día). **CFR:** la definición DORA estricta mide fallas **en producción** (deploys que causan incidentes), no corridas de deploy fallidas; como no hay registro de incidentes de producción, se informa un **proxy** (1 de 5 despliegues falló) y **no** se le asigna categoría.

### 5.1 Detalle y ventana de observación

- **Ventana:** primer deploy **2026-10-20** → hoy (**52 días**). El último deploy fue el **2026-11-20**, por lo que la ventana tiene ~21 días sin despliegues; se informan ambas lecturas: **0,54/sem** sobre toda la ventana y **0,90/sem** sobre la ventana activa (primer→último deploy).
- **Change Lead Time** (por PR desplegado): 0,05 h · 0,36 h · 25,15 h · 2,54 h → **mediana 1,45 h**. La recomendación Datadog de usar la **mediana** evita que el valor de 25 h (un PR que estuvo abierto un día) distorsione el resultado.
- **MTTR:** se separa **main (producción)** de **PRs** para no mezclar la definición DORA (producción) con los fallos de integración en ramas. En `main` hubo **una sola falla** (N=1) restablecida en 29 min; en PRs hubo **15** restablecimientos con mediana de 16 min.

### 5.2 Interpretación

El pipeline es **elite en recuperación** (MTTR < 1 h tanto en producción como en PRs): cuando se rompe, se corrige en la misma sesión de trabajo, en gran medida porque el Quality Gate del TP4 bloquea el merge y el runner self-hosted devuelve feedback en minutos. La **frecuencia** es razonable (High, 0,54/semana): el equipo despliega en ráfagas alrededor de los hitos de cada TP. El **Change Lead Time** es muy bueno (1,45 h): una vez que el PR está abierto, llega a producción rápido; la latencia real está en el **Lead Time del tablero** (4,8 días, sección 4.2), es decir, en la **gestión** y no en la **entrega técnica**. Esa es exactamente la discrepancia que la cátedra pide detectar entre los dos "Lead Times".

---

## 6. Análisis comparativo y discrepancias

Se contrastan las definiciones académicas (Sommerville, SWEBOK v3, ISO/IEC 9126) con las prácticas y estándares de la industria (ISO/IEC 25010, SonarQube, Datadog DORA). Comprender y reconciliar estas divergencias es un objetivo central del TP.

### 6.1 ISO/IEC 9126 vs. ISO/IEC 25010 (mantenibilidad)

| Clásica (SWEBOK v3 / ISO 9126) | Moderna (ISO/IEC 25010 / SQuaRE) | Mapeo que usamos |
|---|---|---|
| Analizabilidad | Analizabilidad | 1:1 |
| Cambiabilidad | Modificabilidad | Se refina |
| Estabilidad | Modularidad (parcial) | La estabilidad por bajo efecto secundario se apoya en modularidad |
| Testeabilidad | Testeabilidad | 1:1 |
| — | Reusabilidad | Nueva (no en 9126) |

**Decisión:** se acepta la estructura de ISO 25010 y se justifica el mapeo. La complejidad cognitiva (M1) mide **analizabilidad**; la cobertura (M2) mide **testeabilidad**; la duplicación y la deuda (M3) impactan **modificabilidad**.

### 6.2 Complejidad ciclomática vs. complejidad cognitiva

| Constructo | CC (McCabe) | Cognitiva (SonarSource) |
|---|---|---|
| `switch` de 10 casos | 10 | 1 |
| 3 `if` anidados | 4 | ≥ 6 |
| `Seedwork` | 15 | **35** |
| `Program.Main` | **18** | 21 |

Un `switch` plano es **fácil de leer** pero **caro de testear** (alta CC, baja cognitiva). Ramas anidadas son lo contrario. Por eso el informe reporta **ambas**: la CC ordena el **esfuerzo de testing** (top: `Program.Main`), la cognitiva ordena la **dificultad de mantenimiento** (top: `Seedwork`). Un solo número habría ocultado que el peor método para testear no es el peor para leer.

### 6.3 Cobertura Coverlet vs. cobertura compuesta de Sonar

Coverlet reporta **cobertura de líneas**; Sonar reporta una métrica **compuesta** que pondera líneas **y** condiciones. Los datos del propio proyecto lo ilustran: sobre la misma suite, la cobertura de **líneas es 75,7 %** pero la **compuesta cae a 71,9 %**, porque las **condiciones solo llegan al 57,6 %**. No es un error: hay `if/else` y ternarios donde los tests ejercitaron la rama verdadera pero no la falsa. La diferencia entre la métrica de líneas y la compuesta es, precisamente, la ponderación de condiciones que introduce Sonar.

### 6.4 Deuda técnica: metáfora de Cunningham vs. modelo SQALE

La deuda de **42 min** no son horas reales de trabajo: SQALE asigna tiempos fijos de remediación por regla (p. ej. minutos por naming, horas por método gigante) y calcula un *ratio* sobre el costo de reescritura. Es una **estimación paramétrica** estandarizada. Además, el conjunto de reglas aplicadas condiciona el valor; un ruleset más amplio reportaría más deuda.

### 6.5 Lead Time del tablero vs. Change Lead Time (DORA)

| Concepto | Alcance | Valor medido |
|---|---|---|
| **Lead Time del tablero** | Creación en Backlog → Done en Trello (gestión) | **4,8 d** (mediana, N=26) |
| **Change Lead Time (DORA)** | Primer commit del PR → despliegue en hosting (entrega técnica) | **1,45 h** (mediana, N=4) |

El primero mide la **eficiencia humana** (priorización, espera en Backlog); el segundo, la **velocidad del pipeline** una vez que el trabajo está en curso. La brecha (4,8 días vs. 1,45 horas) demuestra que el cuello de botella está **antes** del código, en la gestión, no en la entrega.

### 6.6 (Bonus) Análisis de todo el repositorio vs. análisis del backend

El proyecto de Sonar recorre todo el repositorio (backend, frontend, workflows, Docker), mientras que el Eje 1 evalúa el **backend .NET**. Esto explica por qué el rating de seguridad global es **E** (12 vulnerabilidades, casi todas en workflows y JS) aunque el backend tenga **0 bugs** y una sola vulnerabilidad real (el `Dockerfile` como root). Un análisis acotado al backend, como el que configura `sonar-project.properties`, reporta la calidad del producto .NET sin contaminarla con la gobernanza del repositorio.

---

## 7. Diagnóstico de deuda técnica

### 7.1 Mapa de hallazgos

| Ámbito | Hallazgo | Evidencia | Severidad | Riesgo |
|---|---|---|---|---|
| Backend · async | `Migrate/EnsureCreated/Run` síncronos | `Program.cs:166-274` (S6966 ×5) | MAJOR | Medio: bloqueo de hilo en arranque, no async |
| Backend · complejidad | `Seedwork` cognitiva 35 | `DbContextExtensions.cs:9` | Mantenibilidad | Medio: siembra monolítica, difícil de extender |
| Backend · complejidad | `Program.Main` CC 18 / 251 LOC | `Program.cs:25` | Testeabilidad | Medio: composition root sin tests directos |
| Backend · complejidad | `GetProducts` CC 14 / `GetAllOrders` CC 13 | Servicios de consulta | Testeabilidad | Medio: filtros y paginación entrelazados |
| Backend · seguridad | `Dockerfile` corre como root | `Dockerfile:15` (S6471) | MINOR | Bajo: endurecer imagen (usuario no privilegiado) |
| Backend · falso positivo | "Clave JWT expuesta" | `JwtTokenService.cs:29` (S6781) | — | **Descartado:** la clave sale de configuración, no del código (sección 3.4) |
| Entrega · seguridad | 10 issues en workflows (`S6505`, `S7630`, `S7631`, `S7637`) | `.github/workflows` | Vulnerabilidades | Medio: acciones sin pin de SHA, `head_ref` en scripts |
| Frontend | 2 bugs de promesas sin manejo + 3 code smells de accesibilidad | `Home.jsx`, `ListProductsPage.jsx`, `Modal.jsx` | MAJOR | Bajo/Medio: en alcance de otro eje |

### 7.2 Lectura integrada

1. **El backend está sano en mantenibilidad** (rating A, duplicación 0 %, 0 bugs): la deuda de producto es baja y se concentra en **dos hotspots de complejidad** (`Seedwork`, `Program.Main`) y en **mejoras menores** (async en el arranque, endurecer el `Dockerfile`). El hallazgo de la clave JWT se investigó y resultó un **falso positivo**.
2. **La deuda de la capa de entrega supera a la del producto:** 16 de 23 issues viven en workflows, frontend y scripts. El rating de seguridad **E** del proyecto global no refleja la calidad del código .NET, sino la **gobernanza del repositorio** (acciones sin SHA fijo, `npm` sin `--ignore-scripts`, expresiones `head_ref` en scripts).
3. **La latencia es de proceso, no técnica:** el análisis DORA/pruebas (sección 6.5) prueba que el pipeline entrega en horas; los días se pierden en el Backlog y en revisiones puntuales (AT-07, AT-01).

---

## 8. Plan de refactorización y mejora continua (PDCA)

Se seleccionan los **tres componentes con peor desempeño** en las métricas de complejidad (los cuatro métodos con CC > 10 se agrupan en tres componentes). Para cada uno se aplica el ciclo **Plan–Do–Check–Act**.

### 8.1 Componente 1 — `DbContextExtensions.Seedwork`

- **Hallazgo.** `DbContextExtensions.cs:9`, CC **15**, complejidad cognitiva **35** (la peor del sistema), 87 LOC. Code smell: método largo con lógica condicional encadenada por entidad.
- **Impacto y riesgo.** Es el punto de siembra de datos de todos los entornos (dev, testing, demo). Un método monolítico eleva el riesgo de regresiones al agregar entidades y dificulta el testeo aislado. Acopla el arranque de la API a la estructura de datos.
- **Propuesta (patrón Strategy + Template Method).** Extraer una interfaz `IEntitySeeder` con implementaciones por entidad (`ProductSeeder`, `CustomerSeeder`, `OrderSeeder`) y un orquestador que las ejecute en orden. Alternativamente, migrar la siembra a `modelBuilder.Entity<T>().HasData(...)` (seeding declarativo de EF Core) para eliminar el código imperativo.
- **Estimación.** ~6–8 h (5 SP).
- **PDCA:** *Plan* → definir seeders por entidad y su orden. *Do* → extraer clases y orquestador. *Check* → cobertura del nuevo orquestador ≥ 70 % y cognitiva < 10. *Act* → estandarizar el patrón para futuras entidades.

### 8.2 Componente 2 — `Program.Main`

- **Hallazgo.** `Program.cs:25`, CC **18** (la mayor), 251 LOC, más 5 code smells S6966 (llamadas síncronas). Code smell: composition root gigante con migraciones, siembra, Swagger, autenticación y middleware.
- **Impacto y riesgo.** Es el punto de entrada: cualquier error aquí impide el arranque completo. Al tener CC 18, requiere 18 caminos de prueba sólo para el arranque, y no se testea directamente. Los `await` faltantes (S6966) generan bloqueo de hilo al inicializar la base.
- **Propuesta (Template Method / extensiones de `IHost`).** Descomponer en métodos de extensión `AddX(...)`/`UseX(...)` por concern (swagger, auth, datos, middleware) y mover la inicialización de base de datos a un **`IHostedService`** (`DatabaseInitializer`) que use `MigrateAsync`/`EnsureCreatedAsync` de forma asíncrona. Esto resuelve, de paso, los 5 S6966.
- **Estimación.** ~4–6 h (3 SP).
- **PDCA:** *Plan* → enumerar concerns y el hosted service. *Do* → extraer extensiones y hacer async la inicialización. *Check* → CC de `Main` < 10, 0 issues S6966, arranque verificado por la suite de integración. *Act* → documentar el composition root como plantilla.

### 8.3 Componente 3 — Servicios de consulta (`GetProducts` / `GetAllOrders`)

- **Hallazgo.** `ProductsManagementService.GetProducts` CC **14** / cognitiva 13 (40 LOC) y `OrdersManagementService.GetAllOrders` CC **13** / cognitiva 14 (48 LOC). Code smell: filtros, búsqueda y paginación con condicionales anidados en un mismo método.
- **Impacto y riesgo.** Son los endpoints de lectura más usados (catálogo y listado de órdenes). La lógica condicional entrelazada dificulta testear cada filtro por separado y agregar nuevos criterios de búsqueda sin romper los existentes (violación de OCP).
- **Propuesta (patrón Strategy + Specification).** Extraer un `IProductQueryFilter` (y su par para órdenes) con implementaciones por criterio (`ByStatus`, `BySearch`, `ByPagination`) combinables; el servicio aplica la cadena de filtros sobre `IQueryable`. Alternativa: patrón **Specification** para encapsular predicados reutilizables.
- **Estimación.** ~4 h (3 SP).
- **PDCA:** *Plan* → inventariar filtros actuales y sus combinaciones. *Do* → extraer estrategias y componerlas. *Check* → CC por método < 10 y cobertura de cada estrategia ≥ 80 %. *Act* → reutilizar el patrón en nuevos listados.

### 8.4 Verificación de falsos positivos y deuda menor

Como parte del ciclo *Check* del PDCA, se auditaron los hallazgos de mayor severidad:

- **S6781 (JWT, BLOCKER):** se inspeccionó el código y la configuración; la clave se obtiene de `IConfiguration` y no está en el `appsettings.json` versionado. Se descarta como **falso positivo** y se documenta para no incluirlo en el backlog de refactor. (Si se desea, se suprime la regla en el Quality Profile del backend con la justificación correspondiente.)
- **S6966 (async):** se resuelve dentro del refactor de `Program.Main` (8.2).
- **S6471 (Dockerfile root, MINOR):** agregar un `USER` no privilegiado y un stage `runtime` mínimo. Estimación ~1 h.

---

## 9. Conclusiones

1. **Producto — el backend está sano.** Mantenibilidad **A**, duplicación **0 %**, cero bugs en C#. La deuda real es baja y está localizada en **dos hotspots de complejidad** (`Seedwork`, `Program.Main`), una mejora de **async** en el arranque y el endurecimiento del `Dockerfile`. El rating de seguridad **E** del proyecto proviene de la capa de entrega (workflows/JS), no del código .NET; el único hallazgo BLOCKER del backend (S6781) resultó un **falso positivo**.
2. **Cobertura — compuesta 71,9 %.** Líneas 75,7 %, condiciones 57,6 %; el servicio crítico de órdenes llega al 97,9 %. La diferencia entre líneas y compuesta es la ponderación de ramas que introduce Sonar.
3. **Complejidad — importa medir dos veces.** El método con mayor CC (`Program.Main`, testeabilidad) no es el de mayor complejidad cognitiva (`Seedwork`, mantenibilidad). Cuatro métodos superan CC > 10; los tres componentes del PDCA los cubren.
4. **Proceso — alta terminación, capacidad aún no estabilizada.** Sprints 1 y 2 cerraron al **100 %** y el Sprint 3 al **95,2 %** (40/42 SP); la Velocity histórica **24 → 17 → 40 SP** crece con el alcance de cada TP en lugar de estabilizarse, y el Sprint 4 tiene **29 SP en curso**. El Lead Time del tablero (**4,8 d** mediana) muestra que la latencia está en la **gestión**, no en el código.
5. **Entrega — pipeline elite en recuperación, high en frecuencia.** MTTR **29 min** en producción y **16 min** en PRs (elite), Change Lead Time **1,45 h** (elite/high), Deployment Frequency **0,54/sem** (high) y **20 % de despliegues fallidos** (proxy CFR). El equipo corrige rápido y entrega rápido una vez que el PR existe; lo que falta es **desplegar con más continuidad** y **reducir la espera en el Backlog**.
6. **Metodológicamente,** las discrepancias cátedra↔industria no son errores sino **definiciones distintas**: cobertura de líneas vs. compuesta, ciclomática vs. cognitiva, deuda metafórica vs. SQALE, Lead Time de tablero vs. de DORA. El valor del TP5 fue **nombrarlas y reconciliarlas** con evidencia.

### 9.1 Recomendaciones priorizadas

| # | Acción | Impacto | Esfuerzo |
|---|---|---|---|
| 1 | Planificar con capacidad estabilizada (usar la mediana histórica de SP como techo) para bajar la variación entre sprints | Previsibilidad | Cultural |
| 2 | Refactor `Seedwork` (Strategy) y `Program.Main` (extensiones + hosted service async) | Mantenibilidad + resuelve S6966 | 10–14 h |
| 3 | Refactor de servicios de consulta (Strategy/Specification) | Testeabilidad | 4 h |
| 4 | Pin de acciones por SHA y `--ignore-scripts` en workflows; `USER` no root en Docker | Seguridad de la entrega | 3 h |
| 5 | Desplegar de forma más continua (bajar el intervalo entre deploys) | DF a Elite | Cultural |
| 6 | Suprimir S6781 con justificación en el Quality Profile del backend | Limpieza del tablero Sonar | 15 min |

---

## 10. Anexos

### 10.1 Reproducibilidad

| Artefacto | Comando | Salida |
|---|---|---|
| Complejidad por método | `dotnet run --project tools/CodeMetrics -- ICS_TPI2026_backend 10` | `docs/metrics/complexity.csv` |
| Métricas DORA | `pwsh scripts/metrics/dora.ps1` | `docs/metrics/dora.json` |
| Métricas del tablero | `pwsh scripts/metrics/trello.ps1` | `docs/metrics/trello.json` |
| Cobertura compuesta | `node scripts/metrics/coverage.mjs` (sobre `docs/metrics/coverage/*.xml`) | `docs/metrics/coverage.json` |
| Gráficos (SVG + PNG) | `node scripts/metrics/charts.mjs` y captura headless de los SVG | `docs/img/tp5/*` |
| Análisis Sonar (CI) | job `sonar-analysis` de `continuous-integration.yml` | dashboard Sonar |

### 10.2 Fórmulas aplicadas

- **Ciclomática (McCabe):** `v(G) = decisiones + 1` (if, for, foreach, while, do, catch, ternario, case, `&&`, `||`, `??`).
- **Cognitiva:** incremento por estructura de control + penalización por anidamiento; operadores lógicos y saltos suman 1 sin anidar.
- **Velocity:** `V_sprint = Σ SP en Done` · `Ratio = SP_Done / SP_comprometidos × 100`. Los SP provienen de la estimación **Scrum Poker** de Trello (`pluginData` o etiqueta `SP N`).
- **Lead Time del tablero:** `fecha Done − fecha de creación`.
- **Ratio de calidad:** `T_review+QA / cycle time × 100`.
- **Cobertura compuesta:** `(líneas cubiertas + condiciones cubiertas) / (total líneas + total condiciones)`.
- **Deployment Frequency:** `deploys exitosos / semanas de la ventana`.
- **Change Lead Time:** `deploy exitoso − primer commit del PR` (mediana).
- **MTTR:** `timestamp verde − timestamp de la falla` (mediana, separando main y PR).

### 10.3 Fuentes de datos versionadas

- `docs/metrics/dora.json` — DORA (Eje 3), generado 2026-12-11.
- `docs/metrics/trello.json` — proceso (Eje 2), 144 tarjetas, 26 con Done calculable.
- `docs/metrics/complexity.csv` — complejidad por método (Eje 1), 80 métodos de producción.
- `docs/metrics/coverage.json` y `docs/metrics/coverage/*.cobertura.xml` — cobertura compuesta (unión unit + integración + regresión).
- `sonar-project.properties`, `coverlet.runsettings` y el job `sonar-analysis` — instrumentación del Eje 1.
