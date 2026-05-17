# 🏗️ Plan de Desarrollo de Software — Odonto Estetic Cloud

> **Proyecto:** Sistema de Gestión Odontológica  
> **Tipo:** Proyecto Integrador / Tesis de Grado  
> **Equipo:** 3 integrantes  
> **Metodología:** Scrum adaptado (sprints de 2 semanas)

---

## 1. Arquitectura General del Sistema

### 1.1 Patrón Arquitectónico: Monolito Modular

Se recomienda un **monolito modular** sobre microservicios por las siguientes razones:

| Factor | Microservicios | Monolito Modular ✅ |
|--------|---------------|---------------------|
| Equipo de 3 personas | Overhead excesivo | Ideal para equipos pequeños |
| Complejidad de despliegue | Múltiples servicios, orquestación | Un solo artefacto Docker |
| Rendimiento local | Latencia inter-servicio | Comunicación en memoria |
| Debugging | Trazas distribuidas complejas | Stack trace directo |
| Escalabilidad futura | Ya preparado | Migrable a microservicios si crece |

### 1.2 Diagrama de Arquitectura

```mermaid
graph TB
    subgraph "Cliente - Navegador"
        FE[Vue 3 SPA]
    end

    subgraph "Servidor Docker Compose"
        subgraph "Backend - Quarkus"
            API[REST API - JAX-RS]
            SEC[Seguridad - JWT]
            BL[Lógica de Negocio]
            REPO[Repositorios - Panache]
        end
        DB[(PostgreSQL)]
        FS[File System Local]
    end

    FE -->|HTTP/JSON| API
    API --> SEC
    SEC --> BL
    BL --> REPO
    REPO --> DB
    BL -->|Fotos/PDFs| FS
```

### 1.3 Capas Internas del Backend (Monolito Modular)

```
src/main/java/ec/odontoestetic/
├── config/              # Configuración global (CORS, JWT, etc.)
├── common/              # Utilidades, excepciones, DTOs base
│
├── auth/                # MÓDULO: Autenticación
│   ├── entity/
│   ├── dto/
│   ├── repository/
│   ├── service/
│   └── resource/        # (Controlador REST)
│
├── paciente/            # MÓDULO: Gestión de Pacientes
│   ├── entity/
│   ├── dto/
│   ├── repository/
│   ├── service/
│   └── resource/
│
├── clinica/             # MÓDULO: Historia Clínica + Odontograma
│   ├── entity/
│   ├── dto/
│   ├── repository/
│   ├── service/
│   └── resource/
│
├── facturacion/         # MÓDULO: Facturas + Abonos + Sesiones
│   ├── entity/
│   ├── dto/
│   ├── repository/
│   ├── service/
│   └── resource/
│
├── finanzas/            # MÓDULO: Flujo de Caja + Gastos
│   ├── entity/
│   ├── dto/
│   ├── repository/
│   ├── service/
│   └── resource/
│
└── extras/              # MÓDULO: Presupuestos + Certificados
    ├── entity/
    ├── dto/
    ├── repository/
    ├── service/
    └── resource/
```

> **¿Por qué modular?** Cada carpeta es independiente. Si mañana quieres extraer `facturacion` a un microservicio, solo mueves esa carpeta a un nuevo proyecto Quarkus. Cero refactor.

---

## 2. Stack Tecnológico Recomendado

### 2.1 Tabla de Tecnologías

| Capa | Tecnología | Versión | Justificación |
|------|-----------|---------|---------------|
| **Frontend** | Vue 3 + Composition API | 3.5+ LTS | Reactivo, ligero, curva de aprendizaje suave |
| **Routing** | Vue Router | 4.x | SPA con rutas protegidas por rol |
| **Estado** | Pinia | 3.x | Store oficial Vue, reemplaza Vuex |
| **UI Kit** | PrimeVue | 4.x | Componentes profesionales, temas, tablas avanzadas |
| **HTTP Client** | Axios | 1.x | Interceptores para JWT automático |
| **Build** | Vite | 6.x | Build ultra-rápido, HMR instantáneo |
| **Backend** | Quarkus | 3.x LTS | Arranque < 1s, bajo consumo RAM, nativo Java |
| **Java** | OpenJDK | 21 LTS | Soporte hasta 2029, virtual threads |
| **ORM** | Hibernate Panache | Integrado | Active Record pattern, reduce boilerplate |
| **Auth** | SmallRye JWT | Integrado | Generación/validación JWT nativa en Quarkus |
| **Validación** | Hibernate Validator | Integrado | `@Valid`, `@NotBlank`, DTOs validados |
| **JSON** | Jackson + `jsonb` PG | Integrado | Serialización Java ↔ JSON ↔ PostgreSQL |
| **Base de Datos** | PostgreSQL | 16+ | JSONB nativo, índices GIN, particionamiento |
| **Migraciones** | Flyway | Integrado | Versionamiento de schema SQL |
| **Contenedores** | Docker + Docker Compose | Latest | Empaquetado completo del sistema |
| **PDF Export** | OpenPDF o iText | 2.x / 8.x | Generación de historias clínicas y facturas |
| **Testing** | JUnit 5 + REST Assured | Integrado | Tests unitarios + integración de APIs |

### 2.2 Estructura del Frontend

```
src/
├── assets/              # Estilos globales, fuentes
├── components/          # Componentes reutilizables
│   ├── ui/              # Botones, modales, tablas base
│   └── forms/           # Renderizador dinámico de formularios
├── composables/         # Hooks reutilizables (useAuth, usePaciente)
├── layouts/             # AdminLayout, PublicLayout
├── router/              # Rutas + guards por rol
├── stores/              # Pinia stores por módulo
├── views/               # Páginas organizadas por módulo
│   ├── auth/
│   ├── pacientes/
│   ├── clinica/
│   ├── facturacion/
│   ├── finanzas/
│   └── admin/
├── services/            # Llamadas API (axios wrappers)
└── utils/               # Helpers, formatters, validadores
```

---

## 3. División por Módulos y Justificación

### 3.1 Mapa de Dependencias entre Módulos

```mermaid
graph LR
    A[M1: Auth y Roles] --> B[M2: Pacientes]
    A --> C[M3: Catálogos Admin]
    B --> D[M4: Historia Clínica]
    C --> D
    D --> E[M5: Odontograma]
    B --> F[M6: Facturación]
    C --> F
    F --> G[M7: Sesiones Clínicas]
    F --> H[M8: Cobros y Abonos]
    F --> I[M9: Finanzas]
    B --> J[M10: Presupuestos]
    C --> J
    B --> K[M11: Certificados]
    I --> L[M12: Dashboard]
    F --> L
```

### 3.2 Descripción de cada módulo

| Módulo | Contenido | Por qué es independiente |
|--------|-----------|------------------------|
| **M1: Auth** | Login, JWT, roles, permisos, expiración | Base de todo. Sin auth no hay sistema |
| **M2: Pacientes** | CRUD pacientes, inactivación lógica, búsqueda | Entidad central. Todo depende del paciente |
| **M3: Catálogos** | Procedimientos, símbolos, categorías gasto | Datos maestros que alimentan otros módulos |
| **M4: Historia Clínica** | Plantillas JSON, respuestas, versionamiento, firma | Núcleo clínico. Formulario 033 dinámico |
| **M5: Odontograma** | Gráfico interactivo, piezas, caras, símbolos | Componente visual complejo, merece aislamiento |
| **M6: Facturación** | Facturas con detalle, piezas, precios, recargos | Motor financiero. Alimenta sesiones y cobros |
| **M7: Sesiones** | Auto-generadas por factura, archivos adjuntos | Solo lectura + carga de fotos/PDFs |
| **M8: Cobros** | Abonos parciales, estado de cuenta | Vista de deudas del paciente |
| **M9: Finanzas** | Capital, gastos fijos/variables, flujo de caja | Solo para rol Administrador |
| **M10: Presupuestos** | Cotizaciones simple/compuesta, exportar PDF | Independiente de facturación |
| **M11: Certificados** | Certificado médico con procedimiento y firma | Documento simple, baja complejidad |
| **M12: Dashboard** | KPIs, gráficos, estadísticas, comparativas | Consume datos de todos los módulos. Va al final |

---

## 4. Orden Óptimo de Desarrollo

### 4.1 Principio: Construir de adentro hacia afuera

```
Cimientos (auth + BD) → Entidades Core (pacientes + catálogos) → Lógica de Negocio (clínica + facturación) → Reportes (dashboard + PDF)
```

### 4.2 Secuencia recomendada con justificación

| Orden | Módulo | Razón del orden |
|-------|--------|----------------|
| 1° | **Auth + Roles** | Sin esto no se puede probar nada con seguridad |
| 2° | **Pacientes** | Entidad raíz. Todo lo demás se vincula aquí |
| 3° | **Catálogos Admin** | Procedimientos y símbolos se necesitan antes de clínica y facturación |
| 4° | **Historia Clínica** | Depende de pacientes y plantillas. Incluye firma digital |
| 5° | **Odontograma** | Depende de historia clínica y catálogo de símbolos |
| 6° | **Facturación** | Depende de pacientes y catálogo de procedimientos |
| 7° | **Sesiones Clínicas** | Se auto-genera al facturar. Incluye archivos adjuntos |
| 8° | **Cobros y Abonos** | Depende de facturas existentes |
| 9° | **Presupuestos** | Similar a facturación pero independiente |
| 10° | **Certificados** | Baja complejidad, se hace rápido |
| 11° | **Finanzas** | Depende de facturas y gastos acumulados |
| 12° | **Dashboard** | Último porque consume datos de TODOS los módulos |

---

## 5. Diseño Inicial de Base de Datos

### 5.1 Orden de creación de tablas (por dependencias FK)

```mermaid
graph TD
    subgraph "Fase 1 - Cimientos"
        T1[rol]
        T2[usuario]
        T3[paciente]
        T1 --> T2
    end

    subgraph "Fase 2 - Catálogos"
        T4[catalogo_simbolo]
        T5[catalogo_procedimiento]
        T6[plantilla_formulario]
        T7[categoria_gasto]
    end

    subgraph "Fase 3 - Core Clínico"
        T8[historia_clinica]
        T9[odontograma]
        T10[odontograma_detalle]
        T2 --> T8
        T3 --> T8
        T6 --> T8
        T8 --> T9
        T9 --> T10
        T4 --> T10
    end

    subgraph "Fase 4 - Facturación"
        T11[factura]
        T12[factura_detalle]
        T13[abono]
        T14[sesion_clinica]
        T15[archivo_clinico]
        T3 --> T11
        T2 --> T11
        T11 --> T12
        T5 --> T12
        T11 --> T13
        T11 --> T14
        T14 --> T15
    end

    subgraph "Fase 5 - Finanzas y Extras"
        T16[gasto]
        T17[capital]
        T18[presupuesto]
        T19[presupuesto_detalle]
        T20[certificado]
        T7 --> T16
        T2 --> T17
        T18 --> T19
        T5 --> T19
        T3 --> T20
    end
```

### 5.2 Relaciones Críticas desde el Inicio

| Relación | Cardinalidad | Por qué es crítica |
|----------|-------------|-------------------|
| `paciente` → `historia_clinica` | 1:N | Un paciente tiene N historias (1/año). Core del sistema |
| `historia_clinica` → `plantilla_formulario` | N:1 | Versionamiento. Sin esto el JSON no tiene contexto |
| `historia_clinica` → `odontograma` | 1:1 | Cada historia tiene exactamente un odontograma |
| `factura` → `sesion_clinica` | 1:1 | La sesión se auto-genera al facturar |
| `factura` → `factura_detalle` | 1:N | Sin detalle no hay factura |
| `factura` → `abono` | 1:N | Control de pagos parciales |
| `usuario` → `rol` | N:1 | Permisos y restricción de vistas |

### 5.3 Entidades Preparadas para Escalabilidad

| Entidad | Diseño Escalable | Futuro posible |
|---------|-----------------|----------------|
| `plantilla_formulario` | JSON dinámico + versión | Agregar campos sin migración SQL |
| `catalogo_simbolo` | Tabla independiente con `activo` | Nuevos símbolos sin tocar código |
| `catalogo_procedimiento` | Código CIE + precio editable | Integración futura con SRI |
| `rol` → `permisos` (JSONB) | Permisos granulares en JSON | Nuevos roles sin ALTER TABLE |
| `categoria_gasto` | Catálogo dinámico CRUD | Doctor agrega categorías sin dev |
| `archivo_clinico` → `ruta_archivo` | Path local hoy | Migrable a S3/MinIO en la nube |

---

## 6. Flujo Recomendado de Desarrollo

### 6.1 Regla de Oro: Vertical Slice

No construir todo el backend y luego todo el frontend. En cada sprint se entrega:

```
[API endpoint] + [Pantalla funcional] + [Test] = Feature completa
```

### 6.2 Timeline por Integrante

Dado el equipo de 3 personas, la distribución paralela recomendada es:

| Sprint | Integrante 1 (Arquitecto) | Integrante 2 (Backend) | Integrante 3 (Frontend) |
|--------|--------------------------|----------------------|------------------------|
| S0 | Setup Docker + BD + Flyway | Setup Quarkus + entities base | Setup Vue + Router + PrimeVue |
| S1 | Auth JWT + roles | API pacientes CRUD | Login + Layout admin + Sidebar |
| S2 | API historia clínica + plantilla | API catálogos (símbolos, procedimientos) | CRUD pacientes + búsqueda |
| S3 | Motor renderizado JSON form | API odontograma | Formulario dinámico (renderizador) |
| S4 | API facturación completa | API sesiones + archivos | Odontograma interactivo (canvas) |
| S5 | API cobros + abonos | API finanzas (gastos, capital) | Pantalla facturación |
| S6 | API presupuestos + certificados | API dashboard (queries stats) | Cobros + estado de cuenta |
| S7 | Exportación PDF | Tests integración | Finanzas + presupuestos |
| S8 | Docker producción | Seguridad + edge cases | Dashboard + gráficos |
| S9 | Documentación técnica | Testing final | Polish UI + responsive |

---

## 7. Roadmap por Fases

### Fase 0 — Infraestructura (Sprint 0) — 1 semana

**Objetivo:** Que todo el equipo pueda ejecutar el proyecto con un solo comando.

- [ ] Crear repositorio Git (monorepo o 2 repos: front + back)
- [ ] `docker-compose.yml` con PostgreSQL 16 + pgAdmin
- [ ] Proyecto Quarkus generado con extensiones:
  - `quarkus-resteasy-reactive-jackson`
  - `quarkus-hibernate-orm-panache`
  - `quarkus-jdbc-postgresql`
  - `quarkus-smallrye-jwt`
  - `quarkus-flyway`
- [ ] Proyecto Vue 3 con Vite + PrimeVue + Pinia + Vue Router
- [ ] Primera migración Flyway: `V1__create_rol_usuario.sql`
- [ ] Seed de datos: roles `ADMIN`, `DOCTOR`, `ASISTENTE`
- [ ] README con instrucciones de setup

**Entregable:** `docker-compose up` levanta BD + Backend + Frontend.

---

### Fase 1 — MVP Core (Sprints 1-3) — 6 semanas

**Objetivo:** Login funcional + CRUD pacientes + Historia clínica con formulario dinámico.

#### Sprint 1: Auth + Pacientes
- [ ] Login con JWT (generación + validación + refresh)
- [ ] Guard de rutas Vue por rol
- [ ] Expiración de sesión configurable
- [ ] CRUD Pacientes (crear, buscar por cédula/nombre, inactivar)
- [ ] Validación: cédula ecuatoriana, campos obligatorios
- [ ] Layout admin con sidebar según rol

#### Sprint 2: Catálogos + Plantilla Form 033
- [ ] CRUD catálogo de procedimientos (código CIE, nombre, precio)
- [ ] CRUD catálogo de símbolos (nombre, color, tipo)
- [ ] API plantilla formulario (crear versión, marcar vigente)
- [ ] Seed: Plantilla v1 del Form 033 completo en JSON
- [ ] Panel admin para gestionar catálogos

#### Sprint 3: Historia Clínica Dinámica
- [ ] API crear historia clínica (vincula paciente + plantilla + respuestas JSON)
- [ ] Renderizador dinámico de formularios en Vue (lee JSON de plantilla)
  - Soporta: `text`, `textarea`, `select`, `number`, `date`, `checklist_with_notes`
- [ ] Regla de actualización anual (bloqueo + notificación obligatoria)
- [ ] Captura de firma digital (canvas HTML5)
- [ ] Historial de historias clínicas por paciente (filtro por año)

**Entregable MVP:** Un doctor puede loguearse, registrar pacientes y llenar historias clínicas.

---

### Fase 2 — Módulos Clínicos (Sprints 4-5) — 4 semanas

**Objetivo:** Odontograma interactivo + Facturación completa.

#### Sprint 4: Odontograma + Facturación Base
- [ ] Componente Vue del odontograma interactivo
  - 32 piezas permanentes + 20 temporales
  - Caras: vestibular, palatino/lingual, mesial, distal, oclusal
  - Pintar con símbolos y colores del catálogo
  - Click en pieza → seleccionar símbolo → guardar
- [ ] API guardar/consultar odontograma (detalle por pieza)
- [ ] API factura: crear con detalle de procedimientos + piezas
- [ ] Lógica de recargo 10% por tarjeta
- [ ] Precio editable por línea de factura

#### Sprint 5: Sesiones + Cobros
- [ ] Auto-generación de sesión clínica al facturar
- [ ] Carga de archivos (fotos, PDFs) por sesión
- [ ] Almacenamiento local de archivos (ruta en BD)
- [ ] API abonos parciales a facturas
- [ ] Vista estado de cuenta del paciente
- [ ] Firma y sello del doctor en cada sesión
- [ ] Filtros por fecha y procedimiento

**Entregable:** Flujo completo clínico-financiero por paciente.

---

### Fase 3 — Finanzas y Extras (Sprints 6-7) — 4 semanas

**Objetivo:** Control financiero + presupuestos + certificados + exportación PDF.

#### Sprint 6: Finanzas
- [ ] CRUD categorías de gasto (dinámico, escalable)
- [ ] Registro de gastos (manuales + automáticos recurrentes)
- [ ] Lógica de gastos fijos mensuales auto-registrados
- [ ] Capital inicial: apertura, inyección, retiro
- [ ] Cálculo: `(Capital + Ingresos) - Gastos = Utilidad`
- [ ] Vista solo para rol ADMIN

#### Sprint 7: Presupuestos + Certificados + PDF
- [ ] Presupuesto simple (3 columnas) y compuesto (completo)
- [ ] Valores editables tipo Excel en la tabla
- [ ] Certificado médico con datos de paciente + procedimiento
- [ ] Exportación a PDF:
  - Historia clínica con firma incrustada
  - Odontograma renderizado
  - Factura
  - Presupuesto
  - Certificado
- [ ] Sesiones clínicas exportables (por año o todas)

**Entregable:** Sistema financiero completo + documentos PDF profesionales.

---

### Fase 4 — Dashboard y Pulido (Sprints 8-9) — 4 semanas

**Objetivo:** Estadísticas, optimización, seguridad, deploy producción.

#### Sprint 8: Dashboard + Estadísticas
- [ ] Tarjetas KPI: Ingresos Brutos, Gastos Totales, Utilidad Neta
- [ ] Gráfico: Procedimientos más frecuentes (barras/pastel)
- [ ] Gráfico: Procedimientos más rentables (por ingresos)
- [ ] Gráfico: Comparativa mensual/anual
- [ ] Filtros: por mes, año, rango personalizado
- [ ] Total de pacientes por periodo
- [ ] Librería gráficos: Chart.js o Apache ECharts

#### Sprint 9: Seguridad + Deploy + Documentación
- [ ] Auditoría de seguridad (OWASP Top 10 básico)
- [ ] Rate limiting en endpoints sensibles
- [ ] Validación exhaustiva de inputs (backend + frontend)
- [ ] Sanitización de archivos subidos
- [ ] `Dockerfile` optimizado para Quarkus (multi-stage build)
- [ ] `docker-compose.prod.yml` con volúmenes persistentes
- [ ] Auto-inicio con el sistema operativo
- [ ] Script de backup automatizado de PostgreSQL
- [ ] Manual de usuario básico
- [ ] Documentación técnica de la API (OpenAPI/Swagger)

**Entregable:** Sistema listo para producción en el consultorio.

---

## 8. Resumen Visual del Roadmap

```mermaid
gantt
    title Roadmap Odonto Estetic Cloud
    dateFormat YYYY-MM-DD
    axisFormat %d/%b

    section Fase 0 - Setup
    Infraestructura Docker + Proyectos    :f0, 2026-05-19, 7d

    section Fase 1 - MVP Core
    Auth + Pacientes                       :f1a, after f0, 14d
    Catálogos + Plantilla Form 033         :f1b, after f1a, 14d
    Historia Clínica Dinámica              :f1c, after f1b, 14d

    section Fase 2 - Clínico
    Odontograma + Facturación Base         :f2a, after f1c, 14d
    Sesiones + Cobros + Abonos             :f2b, after f2a, 14d

    section Fase 3 - Finanzas
    Finanzas y Flujo de Caja               :f3a, after f2b, 14d
    Presupuestos + Certificados + PDF      :f3b, after f3a, 14d

    section Fase 4 - Pulido
    Dashboard + Estadísticas               :f4a, after f3b, 14d
    Seguridad + Deploy + Docs              :f4b, after f4a, 14d
```

**Duración total estimada: ~19 semanas (4.5 meses)**

---

## 9. Migraciones Flyway — Orden de Ejecución

```
V1__create_rol_usuario.sql          ← Sprint 0
V2__create_paciente.sql             ← Sprint 1
V3__create_catalogos.sql            ← Sprint 2
V4__create_plantilla_formulario.sql ← Sprint 2
V5__create_historia_clinica.sql     ← Sprint 3
V6__create_odontograma.sql          ← Sprint 4
V7__create_facturacion.sql          ← Sprint 4
V8__create_sesion_archivo.sql       ← Sprint 5
V9__create_abono.sql                ← Sprint 5
V10__create_finanzas.sql            ← Sprint 6
V11__create_presupuesto.sql         ← Sprint 7
V12__create_certificado.sql         ← Sprint 7
V13__create_indexes.sql             ← Sprint 8
V14__seed_data.sql                  ← Sprint 0-2
```

---

## 10. Criterios de Calidad

| Aspecto | Estándar Mínimo |
|---------|----------------|
| **Cobertura de tests** | > 60% en servicios de negocio |
| **Tiempo de arranque** | < 3 segundos (Quarkus dev mode) |
| **Respuesta API** | < 200ms para consultas simples |
| **Responsive** | Funcional en 1024px+ (desktop priority) |
| **Accesibilidad** | Labels en todos los inputs, navegación por teclado |
| **Seguridad** | JWT httpOnly, CORS restringido, inputs validados |
| **Documentación** | Swagger UI auto-generado + README por módulo |
