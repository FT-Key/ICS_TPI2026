### GUÍA DE IMPLEMENTACIÓN, CÁLCULO Y ANÁLISIS DE DISCREPANCIAS: TP N° 5 

### Métricas de Software, Análisis Estático y Rendimiento DevOps 

![][img1]

**🔍 NOTA PEDAGÓGICA Y DISCREPANCIA (CÁTEDRA vs. INDUSTRIA MODERNA) Tema: Propósito de la Guía y Enfoque Crítico de Aprendizaje** 

Esta guía técnica provee el marco conceptual, las fórmulas matemáticas de cálculo para el tablero y el pipeline, el prompt de automatización con IA para configurar la solución .NET, y la plantilla metodológica GQM. Adicionalmente, se incluyen 'Notas Pedagógicas y de Discrepancia' a lo largo de cada sección: al consultar internet, inteligencias artificiales o herramientas de última generación, encontrarán divergencias terminológicas entre la literatura académica clásica (Sommerville, SWEBOK, ISO 9126) y los estándares industriales modernos (ISO 25010, SonarCloud, Datadog DORA). Comprender y reconciliar estas diferencias es un objetivo central de ingeniería de software. 

1. **Fundamentación Teórica de las Métricas de Software** 

De acuerdo con **Sommerville** y el **SWEBOK v3**, la medición formal en ingeniería de software persigue dos objetivos fundamentales: predecir características del producto y controlar el comportamiento de los procesos de desarrollo. 

- **Métricas de Control vs. Métricas de Predicción:** Las métricas de control se asocian a los procesos de gestión (ej. esfuerzo invertido, tiempo de ciclo, defectos reportados) para monitorear desviaciones respecto al plan. Las métricas de predicción miden atributos internos del software (ej. tamaño, complejidad ciclomática) para inferir atributos de calidad externos como la mantenibilidad o confiabilidad. 
- **Atributos Internos y Calidad Externa:** Los atributos externos como la comprensibilidad, testeabilidad y facilidad de mantenimiento no pueden medirse de manera directa. Se cuantifican atributos internos (complejidad ciclomática, profundidad de herencia, acoplamiento) bajo la hipótesis fundada de que valores desfavorables en los atributos internos degradan la calidad externa. 
- **Subcaracterísticas de Mantenibilidad:** El estándar internacional ISO/IEC divide tradicionalmente la mantenibilidad en cuatro factores críticos: Analizabilidad (esfuerzo para diagnosticar fallas o identificar partes a modificar), Cambiabilidad (facilidad para implementar modificaciones), Estabilidad (bajo riesgo de efectos secundarios inesperados) y Testeabilidad (esfuerzo requerido para validar el software modificado). 
- **Medidas Directas vs. Derivadas:** Una medida directa no requiere de otros atributos para su cálculo (ej. número de Story Points completados, cantidad de commits, líneas de código). Una medida derivada resulta de combinar matemáticamente dos o más medidas (ej. velocidad media por sprint, densidad de fallos por KLOC, porcentaje de cobertura de código). 
- **El Paradigma GQM (Goal-Question-Metric):** Formulado por Basili y Rombach, establece que ninguna métrica debe recopilarse sin un propósito explícito. Primero se define una Meta de negocio/calidad (Goal), luego se formulan Preguntas analíticas (Questions) para evaluar dicha meta, y finalmente se seleccionan las Métricas operativas (Metrics) que responden a tales preguntas. 

![][img1]

**🔍 NOTA PEDAGÓGICA Y DISCREPANCIA (CÁTEDRA vs. INDUSTRIA MODERNA) Tema: Evolución Normativa de Mantenibilidad: ISO/IEC 9126 vs. ISO/IEC 25010 (SQuaRE)** 

- Origen Teórico en SWEBOK v3: El SWEBOK v3 (publicado en 2014) basa su apartado de mantenimiento en la clásica norma ISO/IEC 9126-1:2001, citando Analizabilidad, Cambiabilidad, Estabilidad y Testeabilidad. 
- ¿Qué encontrarán en la industria moderna?: Si consultan internet o sistemas modernos de QA, verán la norma vigente ISO/IEC 25010 (familia SQuaRE), que reestructuró la Mantenibilidad en 5 subcaracterísticas: Modularidad, Reusabilidad, Analizabilidad, Modificabilidad y Testeabilidad. 
- Correspondencia de Cátedra: La 'Cambiabilidad' y la 'Estabilidad' de la ISO 9126 fueron refinadas y absorbidas bajo la 'Modificabilidad' y la 'Modularidad' en la ISO 25010. Ambas estructuras son válidas en la evaluación si justifican su mapeo conceptual. 

![][img1]

**🔍 NOTA PEDAGÓGICA Y DISCREPANCIA (CÁTEDRA vs. INDUSTRIA MODERNA) Tema: Complejidad Ciclomática (McCabe) vs. Complejidad Cognitiva (SonarCloud)** 

- Lo que dice la teoría académica (Sommerville 24.4 / SWEBOK): Se evalúa la Complejidad Ciclomática de McCabe (CC), basada en caminos de ejecución independientes (v(G) = E - N + 2P o número de decisiones booleanas + 1). Se concibió principalmente para determinar la Testeabilidad (número mínimo de pruebas unitarias necesarias para cubrir todas las ramas). 
- Lo que mide SonarCloud / SonarQube en la práctica: SonarCloud utiliza la Complejidad Cognitiva (desarrollada por SonarSource). Mientras que un bloque 'switch' con 10 'cases' tiene una alta CC de 10 pero es trivial de leer (Complejidad Cognitiva = 1), estructuras anidadas de tres 'if' sucesivos tienen CC = 4 pero reciben una penalización exponencial en Complejidad Cognitiva (puntuación = 6 o más) porque rompen el flujo mental de lectura del desarrollador. 
- Enfoque del TP5: Los alumnos deben reportar ambas: la Complejidad Ciclomática para estimar el esfuerzo de testing (testeabilidad) y la Complejidad Cognitiva para estimar la dificultad de mantenimiento (analizabilidad y deuda técnica). 

2. **Automatización con IA: Prompt para Integrar Librerías en .NET** 

Para que SonarCloud o cualquier analizador estático recolecte métricas precisas de cobertura de código y calidad, la solución de .NET debe exportar el reporte de Coverlet en formato OpenCover y tener habilitados los analizadores nativos de Roslyn. Los alumnos pueden suministrar el siguiente prompt a un Asistente de IA (GitHub Copilot, Cursor, ChatGPT o Claude): 

![](data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABMAAAATCAYAAAByUDbMAAACvUlEQVR4XpWTWU8TURiG+R3+AQ2C6L9A0LJUoIa2oihGI4Vo4hYjJETZlNpSSOTGC6kbUFq6oglC6U5a2lLolBLScANErkAT7l7Pd2TGGQhBT/LkW+bt22/OOVNUdMLa2PhxKhiOICWsnz787Ni1Hhkz5b6P2ISZt96Ea8Afs72Ijvmiwsg7K2bC6c3x8Ql89kXzC5PdsaTb6M98G/aSvrAwMagwiti63zsHGmDvr0MgGEYgpCQUCiHICBxETjCEqdf18JiuIvDx2bRkNj3UlHUZNZjoqcK9G40wNGvRymIri4abOoYW7S16tN3SMfQ8b7+tx2RvDdxvNPg61PRTMvNaruUc/WqkUikkk8l/hvSOV3Vwm7S/JDO3WZebYmbpdBqzs7NwOp08J7EYD0N9wtZTC49ZZua16AUaOZPJcJaWlqRczvLy8pGevf8KfBa90szRV8vF8/PzCIfD8Pv9nLm5OT4t9YLBIIdq0hL2PjWmh2VmU8ZGwc4mW1lZOUI2m5Vy0UDsiWYuc+NfM59FJziYGYnon2OxGL8O0WiUE4lE+DTUp5wgLUEH5xuSTUZmNnYtcrmcJKJ9EyegKAgCR8wpkt7WW6s085h07DWrsbq6yk9qcXERiURCOn6qabNpSrFHWoJe02vRySYzs8m6q7C2tqbYJ4q0LzSBuFdiL5/PcyYPT+ZlZuMvVSgUCtyQfkxCquPxOM8p0jPqyfnUpVKa0WmOdlzE9va2xNbWlqI+DmvnZbhMstNkN1iwdqqwu7uLnZ0d7O3tcag+CWuXWvkFONlkX3o02N/f/2/sxmZ4BmVmHsv1+IfOSjxQn0NbdQmjFIaqEtypLD6oS9BScQZ3LxXDwPJW1Vm015TiPtNbOyrYF9C8KZnRsnaU42FdGR43nMcTxqP6P7mE5gLrsWcasVeGpywffV4O0eM3N8GsCtoRj5YAAAAASUVORK5CYII=)

**📋 PROMPT PARA ASISTENTE DE IA (COPIAR Y PEGAR EN EL ENTORNO)** Actúa como Principal DevOps & .NET Architect. Necesito que configures mi solución .NET existente para exportar métricas de calidad de código y cobertura, e implementes el flujo de CI en GitHub Actions para su análisis en SonarCloud: 

 ### 1. Paquetes de Cobertura en Proyectos de Test 

Identifica los proyectos de prueba unitaria e integración en la solución (por ejemplo, 'tests/ECommerce.UnitTests' y 'tests/ECommerce.IntegrationTests' o sus nombres equivalentes) y actualiza sus archivos \`.csproj\` con las versiones más recientes de: 

\- \`coverlet.collector\` - \`coverlet.msbuild\` 

 ### 2. Analizadores de Código y Reglas de Calidad en el Backend Principal 

En el archivo \`.csproj\` del proyecto principal de API/Backend (por ejemplo, 'src/ECommerce.API' o su equivalente): 

\- Activa los analizadores nativos de Roslyn incorporando en el \`\<PropertyGroup\>\` principal: \`\`\`xml 

 \<EnableNETAnalyzers\>true\</EnableNETAnalyzers\> \<AnalysisLevel\>latest-recommended\</AnalysisLevel\> 

 \<AnalysisMode\>Recommended\</AnalysisMode\> \<TreatWarningsAsErrors\>false\</TreatWarningsAsErrors\> 

 \`\`\` - Instala el paquete NuGet \`Roslynator.Analyzers\` (versión más reciente) para la detección avanzada de code smells y malas prácticas. 

 ### 3. Pipeline de GitHub Actions (.github/workflows/build.yml) 

Crea o actualiza el archivo \`.github/workflows/build.yml\` para integrar SonarCloud con runner Windows y PowerShell, asegurando la compilación y la recolección de cobertura: 

 - \*\*Disparadores\*\*: Eventos \`push\` y \`pull\_request\` a las ramas principales del equipo (ej: \`main\`, \`development\`). 

\- \*\*Setup\*\*: Configurar JDK (versión 17 o 21, distribución 'zulu' o 'temurin') y el SDK de .NET 8. - \*\*Herramienta SonarScanner\*\*: Instalar/actualizar la herramienta global \`dotnet-sonarscanner\`. - \*\*Análisis y Pruebas\*\*: 

 1. Iniciar el scanner (\`dotnet-sonarscanner begin\`): - Proyecto: /k:"\[REEMPLAZAR\_CON\_TU\_PROJECT\_KEY\]" 

 - Organización: /o:"\[REEMPLAZAR\_CON\_TU\_ORGANIZATION\_KEY\]" - Token: /d:sonar.token="${{ secrets.SONAR\_TOKEN }}" 

 - Reportes de cobertura: /d:sonar.cs.opencover.reportsPaths="\*\*/TestResults/\*\*/coverage.opencover.xml" - Exclusiones: /d:sonar.exclusions="\*\*/bin/\*\*,\*\*/obj/\*\*,\*\*/Migrations/\*\*" 2. Compilar la solución: \`dotnet build --no-incremental\` 

 3. Ejecutar los tests recolectando cobertura en formato OpenCover: \`dotnet test --no-build --collect:"XPlat Code Coverage" -- DataCollectionRunSettings.DataCollectors.DataCollector.Configuration.Format=opencover\` 4. Finalizar el scanner (\`dotnet-sonarscanner end\`): enviando métricas con \`/d:sonar.token="${{ secrets.SONAR\_TOKEN }}"\`. 

 ### 4. Verificación 

Verifica que la solución compile limpiamente con \`dotnet build\` sin errores de dependencias ni conflictos en los archivos de proyecto. 

### pruebas. 

```
 --- 
IMPORTANTE / NOTAS: 
- Si los nombres de los proyectos en la solución difieren de los ejemplos, localiza automáticamente los proyectos equivalentes dentro de la solución sin romper las referencias relativas. 
- No uses rutas fijas en los reportes de cobertura; mantén el patrón wildcard 
"**/TestResults/**/coverage.opencover.xml" para recolectar los resultados de todos los proyectos de 
```

![][img1]

**🔍 NOTA PEDAGÓGICA Y DISCREPANCIA (CÁTEDRA vs. INDUSTRIA MODERNA) Tema: Cálculo de Cobertura: Cobertura de Líneas vs. Ramas vs. Cobertura Compuesta SonarCloud** 

- Lo que suele entenderse en teoría: Muchas fuentes definen la cobertura simplemente como (Líneas Ejecutadas / Total Líneas). Coverlet genera este porcentaje bajo la etiqueta 'Line Coverage'. 
- Lo que calcula SonarCloud: SonarCloud utiliza una métrica compuesta denominada 'Coverage' que pondera tanto las líneas como las ramas condicionales no bifurcadas: 

 Coverage = (Líneas Cubiertas + Condiciones Cubiertas) / (Total Líneas + Total Condiciones) 

- Advertencia de Discrepancia: Si en Coverlet observan un 80% de cobertura de líneas pero SonarCloud les muestra un 68%, no se trata de un error. La discrepancia radica en que hay bloques condicionales (if/else o ternarios) donde los tests evaluaron la rama verdadera pero omitieron la rama falsa. 

![][img1]

**🔍 NOTA PEDAGÓGICA Y DISCREPANCIA (CÁTEDRA vs. INDUSTRIA MODERNA) Tema: Deuda Técnica: Metáfora de Ward Cunningham vs. Modelo Algorítmico SQALE en SonarCloud** 

- Teoría Clásica: Ward Cunningham concibió la 'Deuda Técnica' como una analogía financiera: atajos deliberados tomados hoy generan intereses (tiempo extra de desarrollo futuro). 
- Implementación en SonarCloud: SonarCloud cuantifica la deuda mediante el modelo SQALE (Software Quality Assessment based on Lifecycle Expectations). Asigna tiempos predeterminados fijos de remediación a cada regla violada (ej. 5 min por violación de nombres, 20 min por duplicación, 1 hora por método gigante) y calcula el 'Technical Debt Ratio' dividiendo el costo de remediación sobre el costo estimado de reescribir la aplicación. 
- Aclaración de Cátedra: Las 'horas' o 'días' de deuda técnica que reporta SonarCloud son una aproximación paramétrica estandarizada, no un registro real de las horas que el equipo tardará en solucionar los problemas. 

**Ejemplo de nuevo pipeline para Github Actions – SonarCloud** name: SonarQube 

on: push: 

 branches: - main 

 - development pull\_request: 

 types: \[opened, synchronize, reopened\] branches: 

 - main - development 

jobs: build: 

 name: Build and analyze runs-on: windows-latest steps: 

 - name: Set up JDK 21 uses: actions/setup-java@c1e323688fd81a25caa38c78aa6df2d33d3e20d9 # v4.8.0 with: 

 java-version: 21 distribution: 'zulu' 

 - name: Set up .NET 8 SDK uses: actions/setup-dotnet@v4 with: 

 dotnet-version: '8.0.x' 

 - uses: actions/checkout@34e114876b0b11c390a56381ad16ebd13914f8d5 # v4.3.1 with: 

 fetch-depth: 0 

 - name: Cache SonarQube Cloud packages uses: actions/cache@0057852bfaa89a56745cba8c7296529d2fc39830 # v4.3.0 with: 

 path: ~\\sonar\\cache key: ${{ runner.os }}-sonar restore-keys: ${{ runner.os }}-sonar 

 - name: Cache SonarQube Cloud scanner id: cache-sonar-scanner 

 uses: actions/cache@0057852bfaa89a56745cba8c7296529d2fc39830 # v4.3.0 with: 

 path: ${{ runner.temp }}\\scanner key: ${{ runner.os }}-sonar-scanner 

 restore-keys: ${{ runner.os }}-sonar-scanner 

 - name: Install SonarQube Cloud scanner if: steps.cache-sonar-scanner.outputs.cache-hit != 'true' shell: powershell 

 run: \| New-Item -Path ${{ runner.temp }}\\scanner -ItemType Directory dotnet tool update dotnet-sonarscanner --tool-path ${{ runner.temp }}\\scanner 

 - name: Build and analyze env: 

 SONAR\_TOKEN: ${{ secrets.SONAR\_TOKEN }} shell: powershell 

 run: \| ${{ runner.temp }}\\scanner\\dotnet-sonarscanner begin /k:"IyCS-2026\_ICS2026- backend" /o:"iycs-2026" /d:sonar.token="${{ secrets.SONAR\_TOKEN }}" /d:sonar.cs.opencover.reportsPaths="\*\*/TestResults/\*\*/coverage.opencover.xml" /d:sonar.exclusions="\*\*/bin/\*\*,\*\*/obj/\*\*,\*\*/Migrations/\*\*" 

 dotnet build --no-incremental dotnet test --no-build --collect:"XPlat Code Coverage" -- DataCollectionRunSettings.DataCollectors.DataCollector.Configuration.Format=opencover ${{ runner.temp }}\\scanner\\dotnet-sonarscanner end /d:sonar.token="${{ secrets.SONAR\_TOKEN }}" 

3. **Procedimiento y Fórmulas de Cálculo para el Tablero Ágil (Trello)** 

Las métricas de proceso permiten cuantificar el ritmo de entrega y detectar atascos. Los equipos deben acceder al historial de actividades de sus tableros de Trello (Sprints 1, 2 y 3) y aplicar los siguientes procedimientos de cálculo: 

| **Métrica Ágil**  | **Fórmula Matemática / Procedimiento**  | **Interpretación de Ingeniería (Kniberg & SWEBOK)**  |
| --- | --- | --- |
| **1. Velocidad del Equipo** V\_sprint = Σ (Story Points de tarjetas que **(Velocity)** alcanzaron 'DONE' cumpliendo DoD) Ratio Cumplimiento = (SP Hechos / SP Comprometidos en To Do) \* 100  | **1. Velocidad del Equipo** V\_sprint = Σ (Story Points de tarjetas que **(Velocity)** alcanzaron 'DONE' cumpliendo DoD) Ratio Cumplimiento = (SP Hechos / SP Comprometidos en To Do) \* 100  | Capacidad real de entrega del equipo. Según Kniberg, un equipo maduro estabiliza su velocidad con una variabilidad menor al 15% entre sprints consecutivos.  |
| **2. Lead Time Promedio** Lead Time = Fecha Movimiento a 'Done' - Fecha **(Tablero)** Creación en 'Backlog' Lead Time Medio = (1 / N) \* Σ (Lead Time\_i)  | **2. Lead Time Promedio** Lead Time = Fecha Movimiento a 'Done' - Fecha **(Tablero)** Creación en 'Backlog' Lead Time Medio = (1 / N) \* Σ (Lead Time\_i)  | Mide la latencia total del sistema desde que una necesidad es concebida hasta que está terminada. Refleja la agilidad organizacional.  |
| **3. Tiempo en Columnas de** T\_calidad = Fecha Salida QA - Fecha Entrada **Calidad (Review & QA)** Code Review Ratio Calidad = (T\_calidad / Cycle Time) \* 100  | **3. Tiempo en Columnas de** T\_calidad = Fecha Salida QA - Fecha Entrada **Calidad (Review & QA)** Code Review Ratio Calidad = (T\_calidad / Cycle Time) \* 100  | Identifica cuellos de botella en la fase de verificación. Si supera el 40%, indica demoras excesivas en la revisión entre pares o fallos reiterados en QA.  |

**Tip Práctico de Extracción en Trello:** Para obtener las marcas de tiempo exactas, abran el reverso de cada tarjeta en Trello y revisen la sección 'Actividad'. Trello registra automáticamente la fecha y hora exacta de cada transición entre listas (ej. 'movió esta tarjeta de In Progress a In Code Review el 14 de oct. a las 18:30'). 

![][img1]

### 🔍 NOTA PEDAGÓGICA Y DISCREPANCIA (CÁTEDRA vs. INDUSTRIA MODERNA) Tema: Lead Time de Gestión (Trello/Kanban) vs. Change Lead Time (DORA / CI/CD) 

- Ambigüedad en la Literatura: El término 'Lead Time' genera confusión frecuente entre los alumnos porque se utiliza en dos niveles totalmente distintos. 
- Lead Time del Tablero (Nivel de Gestión / Producto): Abarca el tiempo desde que el requerimiento se crea en Trello (Backlog) hasta que la tarjeta se archiva en 'Done'. Mide la eficiencia del flujo de trabajo humano y la gestión de prioridades del equipo. 
- Change Lead Time de DORA (Nivel de Entrega Técnica): Mide exclusivamente el tiempo desde el primer commit en Git hasta que el cambio está desplegado y activo en el servidor de hosting. No toma en cuenta cuánto tiempo estuvo la idea esperando en el Backlog. 

4. **Procedimiento de Cálculo para Métricas DORA (GitHub Actions)** 

### A partir del historial de ejecuciones en la pestaña 'Actions' de su repositorio de GitHub, los alumnos relevarán las cuatro métricas DORA que conectan el rendimiento de entrega con la estabilidad del sistema: 

| **Métrica DORA**  | **Fórmula y Cálculo desde GitHub Actions**  | **Categorización Estándar de la Industria**  |
| --- | --- | --- |
| **1. Deployment Frequency** DF = Total de ejecuciones exitosas de **(Frecuencia de Despliegue)** despliegue / Período en semanas Contar en GitHub Actions los workflows de despliegue finalizados en verde sobre 'main' o hosting.  | **1. Deployment Frequency** DF = Total de ejecuciones exitosas de **(Frecuencia de Despliegue)** despliegue / Período en semanas Contar en GitHub Actions los workflows de despliegue finalizados en verde sobre 'main' o hosting.  | • Elite: Múltiples despliegues por día. • High: Entre 1 vez por semana y 1 por mes. • Medium / Low: Menos de una vez al mes.  |
| **2. Change Lead Time (Tiempo** CLT = Timestamp de Despliegue Exitoso - **de Entrega del Cambio)** Timestamp del Primer Commit del PR Recomendación Datadog: Calcular la MEDIANA de los tiempos de entrega de cambios.  | **2. Change Lead Time (Tiempo** CLT = Timestamp de Despliegue Exitoso - **de Entrega del Cambio)** Timestamp del Primer Commit del PR Recomendación Datadog: Calcular la MEDIANA de los tiempos de entrega de cambios.  | • Elite: Menos de 1 hora. • High: Entre 1 día y 1 semana. • Medium / Low: Más de 1 mes.  |
| **3. Time to Restore Service** MTTR = Timestamp de Restauración Verde - **(Tiempo de Recuperación -** Timestamp de la Falla Original **MTTR)** Tiempo transcurrido hasta lograr que el pipeline vuelva a verde tras un fallo.  | **3. Time to Restore Service** MTTR = Timestamp de Restauración Verde - **(Tiempo de Recuperación -** Timestamp de la Falla Original **MTTR)** Tiempo transcurrido hasta lograr que el pipeline vuelva a verde tras un fallo.  | • Elite: Menos de 1 hora. • High: Menos de 1 día. • Medium / Low: Más de 1 semana.  |

5. **Plantilla Guía para la Matriz GQM (Goal-Question-Metric)** 

### En el informe técnico, los estudiantes no deben limitarse a transcribir números aislados. Deben justificar su recolección mediante al menos dos matrices GQM completas. A continuación se presenta un modelo de referencia que pueden adaptar: 

| **Nivel Jerárquico GQM**  | **Formulación en el Proyecto E-Commerce**  | **Métrica Asociada y Umbral Objetivo**  |
| --- | --- | --- |
| **META (Goal) Nivel Conceptual**  | Propósito: Mejorar la Mantenibilidad y Atributo externo de calidad (ISO 25010 / Testeabilidad del Backend .NET. SWEBOK Cap. 5 §2.4). Objeto: Código fuente de la Web API. Punto de Vista: Desarrolladores y Responsables de Calidad. Contexto: Sistema e-commerce brownfield.  | Propósito: Mejorar la Mantenibilidad y Atributo externo de calidad (ISO 25010 / Testeabilidad del Backend .NET. SWEBOK Cap. 5 §2.4). Objeto: Código fuente de la Web API. Punto de Vista: Desarrolladores y Responsables de Calidad. Contexto: Sistema e-commerce brownfield.  |
| **PREGUNTAS (Questions) Nivel Operacional**  | Q1: ¿Qué controladores o servicios presentan Interrogantes que evalúan directamente la una complejidad lógica excesiva que dificulta el meta planteada. mantenimiento? Q2: ¿En qué medida el código crítico está respaldado por pruebas automatizadas?  | Q1: ¿Qué controladores o servicios presentan Interrogantes que evalúan directamente la una complejidad lógica excesiva que dificulta el meta planteada. mantenimiento? Q2: ¿En qué medida el código crítico está respaldado por pruebas automatizadas?  |
| **MÉTRICAS (Metrics) Nivel Cuantitativo**  | M1 (para Q1): Complejidad Ciclomática Valores numéricos objetivos que responden (McCabe) y Cognitiva en SonarCloud. Umbral a Q1 y Q2. objetivo: CC \<= 10 por método. M2 (para Q2): Cobertura de Pruebas de Líneas y Ramas con Coverlet. Umbral objetivo: Cobertura \>= 70% en servicios críticos.  | M1 (para Q1): Complejidad Ciclomática Valores numéricos objetivos que responden (McCabe) y Cognitiva en SonarCloud. Umbral a Q1 y Q2. objetivo: CC \<= 10 por método. M2 (para Q2): Cobertura de Pruebas de Líneas y Ramas con Coverlet. Umbral objetivo: Cobertura \>= 70% en servicios críticos.  |

6. **Estructura del Plan de Refactorización y Mejora Continua** 

### Como cierre del informe, los alumnos deben seleccionar los tres componentes con peor desempeño en las métricas y proponer un plan de acción basado en el ciclo PDCA (Plan-Do-Check-Act): 

- **1. Identificación del Hallazgo:** Nombre de la clase/método, valor actual de la métrica (ej. Complejidad Ciclomática = 24, Duplicación = 18%) y tipo de Code Smell clasificado por SonarCloud. 
- **2. Impacto y Riesgo de Mantenibilidad:** Justificación técnica del riesgo de no intervenir (ej. alta probabilidad de regresiones ante cambios, acoplamiento excesivo según métricas CK). 
- **3. Propuesta de Refactorización (Patrones de Diseño):** Estrategia concreta de remediación (ej. extracción de método, reemplazo de condicionales anidados por patrón Strategy o Polimorfismo, desacoplamiento mediante inyección de dependencias). 
- **4. Estimación de Esfuerzo:** Estimación del costo en horas/Story Points para resolver la deuda. 

[img1]: data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABUAAAAVCAYAAACpF6WWAAAC0ElEQVR4XqXSXUhTYRwGcGNdpAXqTPPKj8TPJkFWiJY3YuZHxEgxTVM0ERliiaAQdKEhUpaJbWaSWUpeaBbLNCLYzjYTLbMpqRnihYbobGfbmW7OuadzSsUd9iHsgf/Ve97fec57Xjc3G2kbnFGIxEp8mFBBPLaE9k/zqwAOsJ/bVx70Taz91G0hnZ+JRmErOrt7N5697EZSahqM5i2M/TaCvcdh7nYNIzs3D+OTM3Mq1R+FyWwm6HZSk8lEUGvrCuXk5GJxqQBM2Httpun9/Pq1/AIsrax+MZpBmGmM3ivZM1INSRKmTdOYoLwCizqTc/gt8Q1Ts3OzDEhRlETPjJ6S6HQ6qyFJNTEyOrrcPzDAFOawnd28+aoeLy4tg5rUyg16vZSirKG9o9FopCSpHRKU30SXWGa/bc+EEc0tbVsGPUWwEVujVqtl95ua0frwsX10cIbEu/5BLdOCDdgaGiWetHda6m9V2keH51RoFoosNEpoNPQn2oB2hlkj6R/2qK0LJfwM+6hyanZD2PoUBsO6fD9tSS01VFB0A1lxCfZRiURyMCsnB1qtdpppwUasQJKU0X9efekyHwsLC1y2ZRXxqxbU1tXDYrGMMLCtxszxLCxrlAx4JcPBp+9NZVkR7tTUQkdRvyyAnIZk9AsYnDBsWhQSqUyVnJKGnPxCyORynIpLQijvrHP8Xk01EpNT0EBfme/Ts/hIfDYNKMaQmp6O2PgEnIyJReKFizgWEImcwlKIOl4jOua8cxj0GTfW3UZVhQAFedm4nnsVJUX5WJn/4c+se3H94M31QUBgMAQV1RC96AMv5pxz2FHOxMbDw+MwPL28ERgU8h/u6EX0aQe3YT+JiOLBfRsOCDr+DxY+73G9cVh4FAuuQm2DEMGhPNfg8MgTcHffPorgEPAzs+HD5bqGMgmLiMIhjyPw9PTC0aO+roM78fXzB4fD2QX/AnZHm5oUGAiIAAAAAElFTkSuQmCC
