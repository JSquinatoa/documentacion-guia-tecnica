# 📘 Casos de Uso — Odonto Estetic Cloud

> **Proyecto:** Sistema de Gestión Odontológica  
> **Versión:** 1.0  
> **Organización:** Por actor del sistema

---

## Actores del Sistema

| Actor | Rol | Archivo |
|-------|-----|---------|
| 🩺 Odontólogo Administrador | Acceso total al sistema: clínica, finanzas, configuración | `CU_actor_administrador.md` |
| 👩‍💼 Asistente / Recepcionista | Operaciones de recepción: pacientes, facturación, cobros. Sin acceso a finanzas | `CU_actor_asistente.md` |
| ⚙️ Sistema | Procesos automáticos internos sin intervención humana | `CU_actor_sistema.md` |

---

## Diagrama General de Actores y Módulos

```mermaid
graph LR
    subgraph Actores
        ADM["🩺 Odontólogo Administrador"]
        AST["👩‍💼 Asistente"]
        SIS["⚙️ Sistema"]
    end

    subgraph "Módulos del Sistema"
        M1[Autenticación]
        M2[Pacientes]
        M3[Historia Clínica]
        M4[Odontograma]
        M5[Facturación]
        M6[Sesiones Clínicas]
        M7[Cobros y Abonos]
        M8[Finanzas]
        M9[Presupuestos]
        M10[Certificados]
        M11[Dashboard]
        M12[Administración]
    end

    ADM --> M1
    ADM --> M2
    ADM --> M3
    ADM --> M4
    ADM --> M5
    ADM --> M6
    ADM --> M7
    ADM --> M8
    ADM --> M9
    ADM --> M10
    ADM --> M11
    ADM --> M12

    AST --> M1
    AST --> M2
    AST --> M5
    AST --> M7
    AST --> M9

    SIS --> M3
    SIS --> M5
    SIS --> M6
    SIS --> M8
```

---

## Resumen Cuantitativo

| Actor | Casos de Uso | Módulos con Acceso |
|-------|-------------|-------------------|
| Odontólogo Administrador | 42 | 12 (todos) |
| Asistente | 14 | 5 |
| Sistema | 8 | 4 |
| **Total** | **64** | — |

---

## Convención de Nomenclatura

```
CU-[MÓDULO]-[NÚMERO]
Ejemplo: CU-PAC-003 → Caso de Uso del módulo Pacientes, número 3
```

| Prefijo | Módulo |
|---------|--------|
| AUT | Autenticación |
| PAC | Pacientes |
| HCL | Historia Clínica |
| ODO | Odontograma |
| FAC | Facturación |
| SES | Sesiones Clínicas |
| COB | Cobros y Abonos |
| FIN | Finanzas |
| PRE | Presupuestos |
| CER | Certificados |
| DSH | Dashboard |
| ADM | Administración / Catálogos |
