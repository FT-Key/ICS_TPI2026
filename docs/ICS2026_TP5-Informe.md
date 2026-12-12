# TP N° 5 — Métricas de Software, Análisis Estático y Rendimiento DevOps

**Ingeniería y Calidad del Software — UTN FRT — Comisión 4K2 — Grupo N.º 5 — 2026**

- **Proyecto:** Plataforma E-commerce (API .NET 8 + React + SQL Server) — módulo de Órdenes
- **Repositorio:** https://github.com/FT-Key/ICS_TPI2026
- **Tablero Trello:** https://trello.com/b/0abRcoI7
- **Dashboard SonarQube Cloud:** https://sonarqube.us/dashboard?id=FT-Key_ICS_TPI2026
- **Fecha del corte de datos:** 12 de diciembre de 2026
- **Rama de este documento:** `development` (PR #50 mergeado el 11/12/2026)

**Integrantes**

| # | Integrante |
|---|---|
| 1 | Camila Suarez |
| 2 | Franco Toledo |
| 3 | Juan Robles Reinoso |
| 4 | Julián Augusto Molicia |
| 5 | Sebastián Zelarayán |
| 6 | Vicente Chibilisco |

---

## Resumen ejecutivo

El sistema se midió en tres dimensiones con datos reproducibles: **producto** (SonarQube Cloud + Roslyn + Coverlet), **proceso** (historial del tablero Trello) y **entrega** (GitHub Actions). El backend .NET está **sano** en mantenibilidad (rating **A**, duplicación **0 %**, sin bugs ni code smells graves en C#), con la complejidad concentrada en dos hotspots (`Seedwork` y `Program.Main`). La **cobertura compuesta** de las pruebas alcanza **71,9 %** (líneas 75,7 %, condiciones 57,6 %) y el servicio crítico de órdenes queda cubierto al **97,9 %**. En proceso, los cuatro sprints cerraron con **100 %, 100 %, 95,2 % y 100 %** de cumplimiento (24, 17, 40 y 29 SP); el Lead Time del tablero es de **4,8 días** (mediana, Sprints 1–3; 2,8 d si se incluye el cierre en bloque del Sprint 4, sección 4.5). En entrega, el pipeline es **elite en recuperación** (MTTR 29 min en producción, 16 min en PRs) y **high en frecuencia** (**0,54 despliegues/semana**), con un Change Lead Time de **1,45 h** (elite/high) y un **20 % de despliegues fallidos**. El informe cierra con un plan PDCA sobre los tres componentes más complejos.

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

- El análisis de producto se acota al **backend .NET** (`ICS_TPI2026_backend`): el dashboard mide la solución y su `Dockerfile`. El frontend React, los workflows y los scripts quedaron relevados en el primer análisis del repositorio completo y se documentan como contexto histórico en la sección 6.6; no forman parte de las métricas de producto de este informe.
- La muestra DORA es **pequeña** (5 ejecuciones de despliegue). Toda métrica DORA informa su **N**; las medidas de tendencia usan **mediana**, robusta a valores atípicos.
- Los cuatro sprints (TP2–TP5) están estimados con **Scrum Poker**. La estimación se toma del `pluginData` de Trello (`estimation`) y, si falta, de la etiqueta `SP N`. El Sprint 4 (TP5) cerró al **100 %** (29/29 SP) con las 9 tarjetas en `Done` (sección 4.1).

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

El `begin`/`build`/`end` del scanner se ejecuta desde `ICS_TPI2026_backend`, la carpeta que contiene la solución: así el scanner for .NET asocia cada proyecto al análisis (sin esa condición falla con *"None of the analyzed projects have a valid ProjectGuid"*).

> **Cómo leer esta captura.** Es el **PR Summary** del PR #50 y dice explícitamente **0 líneas nuevas de código**, porque el PR solo agrega configuración de CI y documentación. En un análisis de *pull request*, Sonar evalúa el **código nuevo**: los "0 issues" del panel significan *"este PR no introduce issues"*, **no** que el backend esté limpio. La captura se incluye como evidencia de que el job publica el análisis y el Quality Gate pasa.

Los valores de las secciones 3.2 a 3.5 corresponden al **análisis de la rama `development` al 11/12/2026** (commit `5ac894a`, posterior al merge del PR #50), que es el último análisis completo disponible y el que alimenta el dashboard público. Ese análisis está **acotado al backend .NET** (el alcance del Eje 1). La comparación con el análisis inicial de todo el repositorio —que medía además frontend, workflows y scripts— se documenta en la sección 6.6.

### 3.2 Panorama del proyecto

| Métrica | Valor |
|---|---|
| Líneas de código (ncloc) | **1.612** |
| Archivos | 40 |
| Funciones | 137 |
| Complejidad ciclomática total | 268 |
| Complejidad cognitiva total | 168 |
| Deuda técnica (SQALE) | **25 min** |
| Ratio de deuda | 0,0 % |
| Duplicación de líneas | **0,0 %** (0 líneas, 0 bloques) |
| Mantenibilidad (rating) | **A** (1,0) |
| Confiabilidad (rating) | **A** (1,0) — 0 bugs |
| Seguridad (rating) | E (5,0) — 2 vulnerabilidades (1 es falso positivo, sección 3.4) |
| Issues abiertos | **18** |

Reparto por proyecto (ncloc y complejidad):

| Proyecto | ncloc | Complejidad CC | Complejidad cognitiva |
|---|---|---|---|
| `Dsw2025Tpi.Api` | **617** | 54 | 60 |
| `Dsw2025Tpi.Application` | 534 | 108 | 67 |
| ↳ `.../Application/Services` | 293 | 68 | 45 |
| `Dsw2025Tpi.Data` | 259 | 41 | 37 |
| `Dsw2025Tpi.Domain` | 186 | 65 | 4 |
| `Dockerfile` | 16 | — | 0 |

La complejidad se concentra en `Application/Services` (68 de CC, el 25 % del total) y en `Program.cs` del proyecto `Api` (CC 17, cognitiva 23 y 225 ncloc: el archivo individual más grande). Los proyectos de test quedan fuera del conteo de `ncloc` (Sonar los trata como código de prueba).

> **Sobre el alcance.** Hasta el 10/12/2026 el proyecto de Sonar analizaba todo el repositorio (backend, frontend, workflows y scripts) y reportaba 5.250 ncloc, 694 de CC y 23 issues. Desde el arreglo del pipeline el scanner deriva las fuentes de la solución .NET, por lo que el dashboard mide **solo el backend**: 1.612 ncloc y 18 issues. Los dos conjuntos no son comparables; el informe usa el actual y documenta el anterior en la sección 6.6.

### 3.3 Complejidad ciclomática y cognitiva — Top 5

SonarQube expone complejidad **por archivo**, no por método. Para cumplir el pedido de "los 5 métodos más complejos" se construyó un medidor Roslyn (`tools/CodeMetrics`) que calcula ambos valores por método sobre el código de producción (excluye tests por defecto): 64 archivos, **80 métodos de producción**, CC total 274, cognitiva total 174. Son cifras consistentes con las del dashboard para el mismo backend (268 de CC y 168 de cognitiva): la diferencia son los tipos generados y los archivos que Sonar excluye por configuración.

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

La deuda SQALE total es **25 minutos** y el **ratio de deuda 0,0 %**. Los 18 issues abiertos del backend se clasifican así (desglose exacto por severidad y tipo):

| Severidad | Total | Vulnerabilidades | Code smells | Bugs |
|---|---|---|---|---|
| BLOCKER | 1 | 1 | 0 | 0 |
| MAJOR | 5 | 0 | 5 | 0 |
| MINOR | 1 | 1 | 0 | 0 |
| INFO | 11 | 0 | 11 | 0 |
| **Total** | **18** | **2** | **16** | **0** |

**Detalle de los 18 hallazgos:**

| Regla | Tipo | Severidad | Archivo:línea | Descripción |
|---|---|---|---|---|
| `csharpsquid:S6966` | Code smell | MAJOR | `Program.cs:166,167,174,175,274` (×5) | "Await `MigrateAsync` / `EnsureCreatedAsync` / `RunAsync` en lugar de la versión síncrona" |
| `csharpsquid:S6781` | Vulnerabilidad | BLOCKER | `JwtTokenService.cs:29` | "Clave secreta JWT expuesta" — **falso positivo verificado (ver abajo)** |
| `docker:S6471` | Vulnerabilidad | MINOR | `Dockerfile:15` | La imagen corre como `root` por defecto |
| `external_roslyn:CA1512` (×2), `CA2208` (×2), `CA1860`, `CA1861`, `CA1862` (×3), `CA1869` (×2) | Code smell | INFO | `OrderItem.cs:26,28,42,44`, `DbContextExtensions.cs:13,49`, `OrdersManagementServices.cs:63`, `ProducstManagementServices.cs:113-115`, `OrderBolaTests.cs:46` | Sugerencias del analizador Roslyn (`ThrowIf*`, nombre de parámetro en excepciones, `Any()` en lugar de `Count()`, `StringComparison`); una está en un test (`OrderBolaTests.cs:46`) |

> **Verificación del hallazgo S6781 (falso positivo).** La regla marca `JwtTokenService.cs:29` (`new SymmetricSecurityKey(...)`) como si la clave JWT estuviera *hardcodeada*. La inspección del código muestra lo contrario: el servicio lee la clave de la configuración (`jwtConfig["Key"]`, línea 26) y lanza excepción si falta, y el `appsettings.json` versionado **no define `Jwt:Key`** (se extrajo en la tarjeta AT-02, "Extraer secrets de appsettings.json"). Las únicas apariciones de `Jwt:Key` están en carpetas `bin/` locales que **no se versionan** (artefactos de build obsoletos). El analizador no puede seguir el flujo de datos a través de `IConfiguration` y asume un literal. **Conclusión: el hallazgo se descarta como falso positivo y no se cuenta como deuda del backend.**

Lectura: la deuda del backend es **baja**. No hay **ningún bug**, y de los 16 code smells, 11 son sugerencias `INFO` de analizadores Roslyn (estilo y rendimiento menor) y solo **5 son MAJOR**: los `S6966` de arranque síncrono en `Program.cs`. El único hallazgo de seguridad real es el `Dockerfile` que corre como root; el otro (`S6781`) es el falso positivo documentado. El rating de seguridad **E** se explica por esas dos vulnerabilidades, no por la calidad del código C#.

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

**Contraste con el dashboard (con la fuente explícita).** El análisis de la rama `development` reporta en Sonar **cobertura 70,9 %**, con **78,3 % de líneas** (271/346) y **45,0 % de condiciones** (45/100); esos dos últimos valores no figuran en la captura del PR sino en el panel del proyecto y en `GET /api/measures/component?component=FT-Key_ICS_TPI2026&branch=development` (`line_coverage`, `branch_coverage`, `lines_to_cover`, `conditions_to_cover`), por eso se citan con su fuente.

Las dos mediciones **no son comparables**: Sonar cuenta **346 líneas y 100 condiciones** cubribles, mientras el cálculo local usa **900 y 236**. La brecha viene del alcance configurado en `sonar.coverage.exclusions` (excluye `Program.cs`, las migraciones y los proyectos de test) y de cómo cada herramienta decide qué línea es cubrible. Por eso el informe **no usa el dashboard para validar la cobertura local**: la métrica oficial es la local (sección 3.6), reproducible con `scripts/metrics/coverage.mjs`, y el dashboard se cita como evidencia de que la instrumentación funciona y el Quality Gate pasa.

Lectura de los números:

- El servicio crítico (`OrdersManagementServices`, stock y transacción) queda cubierto al **97,9 %** de líneas por la integración, lo que satisface el umbral del GQM (≥ 70 % en servicios críticos).
- La **cobertura compuesta (71,9 %) es menor que la de líneas (75,7 %)** porque las **condiciones (57,6 %)** se cubren menos que las líneas: hay ramas `else` y ternarios donde los tests ejercitaron un solo camino. Esta es exactamente la diferencia que introduce Sonar respecto de Coverlet (sección 6.3).
- `Dsw2025Tpi.Data` tiene baja cobertura de ramas (13,9 %) porque sus *helpers* de siembra y el seeding por entorno no se ejercitan en todos sus caminos con SQLite.

---

## 4. Eje 2 — Calidad de proceso

Metodología: se extrajo el historial de **acciones** de cada una de las **153 tarjetas** del tablero vía API de Trello, incluyendo las transiciones entre listas (`listBefore` → `listAfter`) con su marca de tiempo. Los sprints se derivaron de las etiquetas de TP (`TP 2`→Sprint 1, `TP3`→Sprint 2, `TP4`→Sprint 3, `TP5`→Sprint 4). Como el tablero se creó copiando una plantilla, **22 tarjetas no tienen acción `createCard`**; en esos casos la fecha de creación se derivó del `ObjectId` de Trello (primeros 4 bytes = segundos Unix), técnica documentada en `scripts/metrics/trello.ps1`. Datos crudos: `docs/metrics/trello.json`.

> **Nota de integridad del tablero.** El tablero es copia de una plantilla y contiene **tarjetas duplicadas** (mismo título en dos o más listas). La métrica se calcula sobre la copia que está etiquetada con su TP; las copias sin etiqueta quedan fuera. Se verificó el conjunto del Sprint 1: son **9 tarjetas** con etiqueta `TP 2` (AT-01, AT-02, AT-03, AT-05, AT-06, AT-07, AT-08, AT-09, AT-10); AT-04 ("Suite de pruebas xUnit") pertenece al TP4 y no lleva `TP 2`, por lo que no integra el Sprint 1.

### 4.1 Velocity del equipo

Los Story Points provienen de la estimación **Scrum Poker** registrada en Trello (`pluginData` del plugin Scrum-for-Trello, campo `estimation`; si la tarjeta no lo tiene, se usa la etiqueta `SP N`). Cada TP del tablero se trata como un sprint.

![Velocity por sprint](img/tp5/velocity.png)

| Sprint | TP | Tarjetas | SP comprometidos | SP completados (Done) | Ratio de cumplimiento |
|---|---|---|---|---|---|
| Sprint 1 | TP2 | 9 | **24** | **24** | **100 %** |
| Sprint 2 | TP3 | 6 | **17** | **17** | **100 %** |
| Sprint 3 | TP4 | 14 | **42** | **40** | **95,2 %** |
| Sprint 4 | TP5 | 9 | **29** | **29** | **100 %** |

- **Sprints 1 y 2 (TP2 y TP3):** **24/24** y **17/17** SP completados (**100 %**). Todo el alcance planificado de ambos incrementos quedó en `Done`.
- **Sprint 3 (TP4):** **40 de 42 SP** completados (**95,2 %**). La única tarjeta pendiente es `[TP4-12] Runner self-hosted` (2 SP), que quedó en `Blocked`.
- **Sprint 4 (TP5):** **29/29 SP** completados (**100 %**), con las 9 tarjetas en `Done`. El cierre se hizo en bloque, sin pasar por las columnas de revisión: se documenta como desviación del proceso en la sección 4.5.
- **Previsibilidad (GQM M1, variación < 15 %):** la Velocity histórica es **24 → 17 → 40 → 29 SP**. La variación entre sprints consecutivos **supera el 15 %**: el equipo planifica por *alcance de entrega* (cada TP es un incremento distinto) y todavía no por capacidad estabilizada. Es una conclusión medible, no una limitación de datos.

### 4.2 Lead Time del tablero

Se midió **desde la creación de la tarjeta hasta su primera entrada a `Done`** sobre las tarjetas del equipo con Done calculable. La muestra total es **N = 35**, pero incluye el cierre en bloque del Sprint 4 (sección 4.5), así que se informan los dos cortes:

![Lead Time por tarjeta](img/tp5/leadtime.png)

| Estimador | Sprints 1–3 (N = 26) | Total, con Sprint 4 (N = 35) |
|---|---|---|
| Media | 131,1 h · **5,46 d** | 105,3 h · **4,39 d** |
| **Mediana** | **115,3 h · 4,80 d** | 67,3 h · 2,80 d |

El corte representativo es el de los **Sprints 1–3**: son las 26 tarjetas que recorrieron el flujo completo. La mediana de **2,80 d** del total no refleja una mejora del proceso: las 9 tarjetas del TP5 se movieron juntas a `Done` el 12/12 a las 00:09, todas con el mismo Lead Time de **30,68 h**, y ese cierre administrativo arrastra la mediana hacia abajo. En ambos cortes la media supera a la mediana, señal de una **cola derecha**: pocas tarjetas arrastradas elevan el promedio.

### 4.3 Tiempo en columnas de calidad (Review & QA)

Tiempo de permanencia acumulado en `In Code Review` + `In QA` y su ratio sobre el cycle time (creación → Done), en los mismos dos cortes que 4.2:

![Permanencia en Review y QA](img/tp5/review-qa.png)

| Estimador | Sprints 1–3 (N = 26) | Total, con Sprint 4 (N = 35) |
|---|---|---|
| Horas en Review+QA — media | 25,3 h | 18,8 h |
| Horas en Review+QA — mediana | **0,7 h** | 0,0 h |
| Ratio sobre cycle time — media | **15,6 %** | 11,6 % |
| Ratio sobre cycle time — mediana | 1,6 % | 0,1 % |
| Tarjetas que superan el umbral 40 % | **3 de 26** | 3 de 35 |

**Cierre en bloque, no mejora.** De las 35 tarjetas, **12 no registran horas en Review/QA**: las **9 del Sprint 4**, cerradas en bloque (sección 4.5), y tres anteriores (`[TP4-12] Runner self-hosted`, `[Docker] Dockerizar API` y `[AT-06] Migrar JWT a cookies HttpOnly`). Esas 12 filas con 0 h son las que llevan la mediana general a 0,0 h. El corte de los Sprints 1–3 (**0,7 h** de mediana, **15,6 %** de ratio medio) describe el proceso real y sigue muy por debajo del umbral del 40 %: la verificación no es el cuello de botella.

**Cuellos de botella puntuales (N = 26).** Exactamente **3 tarjetas de las 26** superan el 40 %:

| Tarjeta | Sprint | Lead Time | Review+QA | Ratio |
|---|---|---|---|---|
| `[AT-07] CartContext para unificar estado global` | 1 | 471,1 h | 455,9 h | **96,8 %** |
| `[TP4-12B] Configurar runner self-hosted en WSL` | 3 | 0,39 h | 0,38 h | **95,6 %** |
| `[TP4-10.1] Agregar prefijo test/ a las ramas` | 3 | 1,22 h | 1,02 h | **83,0 %** |

La de AT-07 estuvo prácticamente todo su ciclo en revisión (deuda técnica de frontend que esperó mucho tiempo); las de TP4-12B y TP4-10.1 son tarjetas de infraestructura brevísimas donde el tiempo de QA pesa proporcionalmente sobre un ciclo de minutos.

> **Aclaración de definición.** Este *Lead Time del tablero* (Backlog → Done) **no** es el *Change Lead Time* de DORA (primer commit → producción). Ambos se calculan y se nombran distinto (sección 6.5).

> **Sobre AT-01.** El **49,2 %** de Review/QA que figuraba en el borrador pertenece a una **copia sin etiqueta** de `[AT-01]` (Lead Time 621,5 h, 306,1 h en revisión), que el tablero arrastra como duplicado y **no integra la muestra de 35**. La copia etiquetada del Sprint 1 registra 38,8 h de Lead Time y 0,01 h de Review/QA (0 %), por lo que no es un cuello de botella. Por eso la tabla lista tres tarjetas y no cuatro.

### 4.4 Evidencias del tablero (Sprint 4)

El Sprint 4 se compone de 9 tarjetas `[TP5-01]` … `[TP5-09]` (29 SP) que cubren los tres ejes, el informe y el plan PDCA. Al cierre del TP5 las 9 tarjetas quedaron en **`Done`** (en bloque, sección 4.5), por eso la evidencia es la columna `Done` completa: **37 tarjetas** (TP2–TP5).

![Columna Done con las tarjetas de TP2 a TP5](img/tp5/board-done.png)

Los gráficos de velocidad, Lead Time y permanencia en Review/QA de las secciones 4.1–4.3 son las capturas de las métricas del tablero. Cada evidencia (complejidad, velocity, Lead Time, Review/QA, DORA y este informe) quedó además **adjunta a la tarjeta TP5 correspondiente** del tablero.

### 4.5 Desviación del proceso: cierre en bloque del Sprint 4

La regla del equipo (definida en el TP2) dice que **ninguna tarjeta llega a `Done` sin pasar por `In Code Review` y `In QA`**. El **12/12/2026 a las 00:09** se movieron las 9 tarjetas del TP5 directamente de la lista `Sprint 4` a `Done`:

- **Mismo timestamp de cierre** en las 9 (00:09) y **Lead Time idéntico** de **30,68 h** (30,69 h en TP5-02), derivado de la creación en lote del 10/12 a las 17:28.
- **0 horas** acumuladas en `In Code Review` y `In QA`: el historial de acciones no registra transiciones por esas columnas.

**Se declara como desviación, no como resultado.** No se reconstruye el paso por revisión porque eso exigiría inventar timestamps: el tablero conserva la evidencia real y el informe la expone. El efecto sobre las métricas está cuantificado en 4.2 y 4.3 —la mediana de Lead Time pasa de **4,80 d** a 2,80 d y la de Review/QA de **0,7 h** a 0,0 h— y por eso los valores representativos son los de los Sprints 1–3. Los cuatro cortes quedan versionados en `docs/metrics/trello.json` (`leadTime`, `calidad`, `calidadConRevision`, `sinCierreEnBloque`).

**Acción correctiva (entra al PDCA de proceso).** Mover cada tarjeta en el momento en que se trabaja (`To Do` → `In Progress` → `In Code Review` → `In QA` → `Done`) y verificar el cumplimiento al cierre de cada sprint. Si una tarjeta no requiere revisión, se deja registrado en la propia tarjeta en lugar de saltear la columna.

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

El pipeline es **elite en recuperación** (MTTR < 1 h tanto en producción como en PRs): cuando se rompe, se corrige en la misma sesión de trabajo, en gran medida porque el Quality Gate del TP4 bloquea el merge y el runner self-hosted devuelve feedback en minutos. La **frecuencia** es razonable (High, 0,54/semana): el equipo despliega en ráfagas alrededor de los hitos de cada TP. El **Change Lead Time** es muy bueno (1,45 h): una vez que el PR está abierto, llega a producción rápido; la latencia real está en el **Lead Time del tablero** (4,8 días, mediana de los Sprints 1–3, sección 4.2), es decir, en la **gestión** y no en la **entrega técnica**. Esa es exactamente la discrepancia que la cátedra pide detectar entre los dos "Lead Times".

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

La deuda de **25 min** no son horas reales de trabajo: SQALE asigna tiempos fijos de remediación por regla (p. ej. minutos por naming, horas por método gigante) y calcula un *ratio* sobre el costo de reescritura. Es una **estimación paramétrica** estandarizada. Además, el conjunto de reglas aplicadas condiciona el valor; un ruleset más amplio reportaría más deuda.

### 6.5 Lead Time del tablero vs. Change Lead Time (DORA)

| Concepto | Alcance | Valor medido |
|---|---|---|
| **Lead Time del tablero** | Creación en Backlog → Done en Trello (gestión) | **4,8 d** (mediana, N=26) |
| **Change Lead Time (DORA)** | Primer commit del PR → despliegue en hosting (entrega técnica) | **1,45 h** (mediana, N=4) |

El primero mide la **eficiencia humana** (priorización, espera en Backlog); el segundo, la **velocidad del pipeline** una vez que el trabajo está en curso. La brecha (4,8 días vs. 1,45 horas) demuestra que el cuello de botella está **antes** del código, en la gestión, no en la entrega. El N=26 excluye el cierre en bloque del Sprint 4 (sección 4.5); con esas 9 tarjetas la mediana cae a 2,8 d, pero por el cierre administrativo, no por una mejora del flujo.

### 6.6 (Bonus) Alcance del análisis: repositorio completo vs. backend

El **primer análisis** (10/12/2026) recorrió todo el repositorio —backend, frontend, workflows y scripts— y reportó **5.250 ncloc**, **102 archivos** y **23 issues** (12 vulnerabilidades, 9 code smells y 2 bugs), con ratings de confiabilidad **C** y seguridad **E**. De esos 23, **7 estaban en el backend** y ninguno era un bug. Ese conjunto es el que sostiene los hallazgos de gobernanza de la sección 7.1 (workflows y frontend).

Desde el arreglo del pipeline, el scanner for .NET deriva las fuentes de la solución y el **dashboard mide solo el backend**: **1.612 ncloc**, **40 archivos** y **18 issues**, con confiabilidad **A** y mantenibilidad **A**. El cambio es deliberado: el Eje 1 evalúa el **producto .NET**, no la gobernanza del repositorio, y así el Quality Gate no se contamina con hallazgos de `.github/workflows` o JavaScript.

**Efecto sobre este informe.** Las métricas de producto (secciones 3.2 a 3.5) son las del análisis actual del backend; los hallazgos de workflows y frontend se conservan en la sección 7.1 identificados como parte del *snapshot* inicial del repositorio completo, porque siguen siendo deuda real del proyecto aunque ya no estén en el alcance del dashboard.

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
| Entrega · seguridad *(snapshot 10/12)* | 10 issues en workflows (`S6505`, `S7630`, `S7631`, `S7637`) | `.github/workflows` | Vulnerabilidades | Medio: acciones sin pin de SHA, `head_ref` en scripts |
| Frontend *(snapshot 10/12)* | 2 bugs de promesas sin manejo + 3 code smells de accesibilidad | `Home.jsx`, `ListProductsPage.jsx`, `Modal.jsx` | MAJOR | Bajo/Medio: en alcance de otro eje |

> Las dos últimas filas provienen del **análisis del repositorio completo del 10/12/2026** y ya no aparecen en el dashboard actual (que mide solo el backend). Se mantienen porque son deuda real del proyecto y explican el rating global de ese corte (sección 6.6).

### 7.2 Lectura integrada

1. **El backend está sano en mantenibilidad** (rating A, duplicación 0 %, 0 bugs): la deuda de producto es baja y se concentra en **dos hotspots de complejidad** (`Seedwork`, `Program.Main`) y en **mejoras menores** (async en el arranque, endurecer el `Dockerfile`). El hallazgo de la clave JWT se investigó y resultó un **falso positivo**.
2. **Seguridad: el rating E lo fija un falso positivo.** De los **18 issues del backend**, 16 son code smells (5 `S6966` MAJOR de arranque síncrono y 11 sugerencias INFO de Roslyn) y 2 son vulnerabilidades: el `Dockerfile` que corre como root (MINOR) y `S6781` (BLOCKER, descartado por verificación). Sonar califica la peor severidad abierta, así que el rating **E** (5,0) corresponde a ese BLOCKER: descontado el falso positivo quedaría en **B** por la única vulnerabilidad real. No hay bugs.
3. **Deuda de gobernanza (snapshot 10/12, otro alcance).** En el análisis del repositorio completo, **16 de 23 issues** estaban en workflows, frontend y scripts (acciones sin SHA fijo, `head_ref` en scripts, promesas sin manejo). Siguen siendo deuda real del proyecto y se conservan en 7.1 marcadas como *snapshot*, aunque el dashboard actual ya no las mida porque está acotado al backend.
4. **La latencia es de proceso, no técnica:** el análisis DORA/pruebas (sección 6.5) prueba que el pipeline entrega en horas; los días se pierden en el Backlog y en revisiones puntuales (AT-07, TP4-12B, TP4-10.1).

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

1. **Producto — el backend está sano.** Mantenibilidad **A**, duplicación **0 %**, cero bugs en C#, deuda de **25 min**. La deuda real es baja y está localizada en **dos hotspots de complejidad** (`Seedwork`, `Program.Main`), una mejora de **async** en el arranque y el endurecimiento del `Dockerfile`. El rating de seguridad **E** (5,0) lo fija el único BLOCKER (`S6781`), que resultó un **falso positivo**: descontado, el rating sería **B** por la vulnerabilidad real del `Dockerfile`.
2. **Cobertura — compuesta 71,9 %.** Líneas 75,7 %, condiciones 57,6 %; el servicio crítico de órdenes llega al 97,9 %. La diferencia entre líneas y compuesta es la ponderación de ramas que introduce Sonar.
3. **Complejidad — importa medir dos veces.** El método con mayor CC (`Program.Main`, testeabilidad) no es el de mayor complejidad cognitiva (`Seedwork`, mantenibilidad). Cuatro métodos superan CC > 10; los tres componentes del PDCA los cubren.
4. **Proceso — alta terminación, capacidad aún no estabilizada.** Sprints 1 y 2 cerraron al **100 %** (24/24 y 17/17 SP), el Sprint 3 al **95,2 %** (40/42 SP) y el Sprint 4 (TP5) al **100 %** (29/29 SP), aunque este último se cerró **en bloque** y sin pasar por Review/QA: se declara como desviación en la sección 4.5. La Velocity histórica **24 → 17 → 40 → 29** crece con el alcance de cada TP en lugar de estabilizarse. El Lead Time del tablero (**4,8 d** mediana, N=26) muestra que la latencia está en la **gestión**, no en el código.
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
- `docs/metrics/trello.json` — proceso (Eje 2), 153 tarjetas, 35 con Done calculable (26 en los Sprints 1–3 y 9 del cierre en bloque del Sprint 4).
- `docs/metrics/complexity.csv` — complejidad por método (Eje 1), 80 métodos de producción.
- `docs/metrics/coverage.json` y `docs/metrics/coverage/*.cobertura.xml` — cobertura compuesta (unión unit + integración + regresión).
- `sonar-project.properties`, `coverlet.runsettings` y el job `sonar-analysis` — instrumentación del Eje 1.
