# ⚙️ Casos de Uso — Actor: Sistema (Procesos Automáticos)

> **Rol:** Procesos internos que se ejecutan sin intervención humana.  
> **Disparador:** Eventos del sistema, temporización o reglas de negocio.  
> **Visibilidad:** El usuario no interactúa directamente con estos procesos, pero percibe sus resultados.

---

## Alcance del Actor

```mermaid
graph TB
    SIS(("⚙️ Sistema"))

    SIS --> HCL[Historia Clínica]
    SIS --> FAC[Facturación]
    SIS --> SES[Sesiones Clínicas]
    SIS --> FIN[Finanzas]

    style HCL fill:#ff9f43
    style FAC fill:#ff9f43
    style SES fill:#ff9f43
    style FIN fill:#ff9f43
```

---

## Diagrama de Casos de Uso

```mermaid
graph LR
    S(("⚙️ Sistema")) --> CU1["CU-SIS-001<br/>Verificar Expiración Anual"]
    S --> CU2["CU-SIS-002<br/>Bloquear Creación Odontograma"]
    S --> CU3["CU-SIS-003<br/>Auto-generar Sesión Clínica"]
    S --> CU4["CU-SIS-004<br/>Calcular Totales Factura"]
    S --> CU5["CU-SIS-005<br/>Aplicar Recargo Tarjeta"]
    S --> CU6["CU-SIS-006<br/>Actualizar Estado Factura"]
    S --> CU7["CU-SIS-007<br/>Registrar Gastos Recurrentes"]
    S --> CU8["CU-SIS-008<br/>Expirar Sesión por Inactividad"]
```

---

## Detalle de Casos de Uso

| ID | Caso de Uso | Disparador | Descripción |
|----|-------------|-----------|-------------|
| CU-SIS-001 | Verificar Expiración Anual de Historia Clínica | Al buscar/acceder a un paciente | El sistema compara la `fecha_expiracion` de la última historia clínica con la fecha actual. Si ha expirado (> 365 días), muestra una notificación modal NO cancelable que obliga al doctor a crear una nueva historia clínica antes de cualquier otra acción. |
| CU-SIS-002 | Bloquear Creación de Odontograma | Al intentar crear odontograma sin historia vigente | Si el paciente no tiene historia clínica vigente (expirada o inexistente), el sistema impide la creación de un nuevo odontograma y redirige al formulario de historia clínica. |
| CU-SIS-003 | Auto-generar Sesión Clínica | Al confirmar/guardar una factura | Al registrar una factura exitosamente, el sistema crea automáticamente un registro en `sesion_clinica` con: procedimiento, piezas dentales, código diagnóstico CIE (asociado al procedimiento), fecha, y doctor responsable (usuario que facturó). |
| CU-SIS-004 | Calcular Totales de Factura | Al agregar/modificar líneas de detalle | Por cada cambio en el detalle de la factura, el sistema recalcula: subtotal por línea (precio × cantidad de piezas), subtotal general, recargo si aplica, y total final. |
| CU-SIS-005 | Aplicar Recargo por Tarjeta | Al seleccionar método de pago "Tarjeta" | Si el método de pago es tarjeta, el sistema calcula automáticamente el 10% adicional sobre el subtotal y lo suma al total. Si cambia a efectivo, lo remueve. |
| CU-SIS-006 | Actualizar Estado de Factura | Al registrar un abono | Después de cada abono, el sistema recalcula `total_abonado` y `saldo_pendiente`. Actualiza el estado: `PENDIENTE` si saldo > 0 y no hay abonos, `PARCIAL` si hay abonos pero saldo > 0, `PAGADA` si saldo = 0. |
| CU-SIS-007 | Registrar Gastos Fijos Recurrentes | Inicio de cada mes (trigger temporal) | El primer día de cada mes, el sistema auto-registra los gastos marcados como recurrentes (arriendo, sueldos, servicios) en la tabla `gasto` con el mes y año correspondiente. |
| CU-SIS-008 | Expirar Sesión por Inactividad | Temporizador JWT | Si el token JWT expira (configurado según jornada laboral), el sistema cierra la sesión automáticamente, limpia el estado local y redirige al login. |

---

## Diagrama de Flujo: Regla de Actualización Anual

```mermaid
flowchart TD
    A[Usuario busca paciente] --> B{Paciente tiene historia clínica?}
    B -->|No| C[Permitir crear primera historia]
    B -->|Sí| D{Última historia expiró?}
    D -->|No| E[Acceso normal al paciente]
    D -->|Sí| F[Modal NO cancelable]
    F --> G[Mensaje: Este paciente cumplió su año de registro]
    G --> H[Botón: Actualizar Ahora]
    H --> I[Redirige a crear nueva historia clínica]
    I --> J[Se mantienen: cédula, nombres, apellidos, fecha nacimiento]
    J --> K[Se solicitan nuevamente: teléfono, dirección, datos clínicos, firma]
```

---

## Diagrama de Flujo: Auto-generación de Sesión

```mermaid
flowchart TD
    A[Doctor confirma factura] --> B[Sistema guarda factura + detalle]
    B --> C[Sistema crea sesion_clinica automáticamente]
    C --> D[Copia procedimiento y piezas del detalle]
    D --> E[Asigna código CIE del procedimiento]
    E --> F[Registra fecha actual y doctor]
    F --> G[Sesión disponible en perfil del paciente]
    G --> H[Doctor puede agregar fotos/radiografías después]
```

---

## Diagrama de Flujo: Cálculo de Factura

```mermaid
flowchart TD
    A[Usuario agrega línea de detalle] --> B[Selecciona procedimiento]
    B --> C[Selecciona piezas dentales]
    C --> D["Precio = precio_base × cantidad_piezas"]
    D --> E{Doctor modificó precio?}
    E -->|Sí| F[Usa precio_aplicado custom]
    E -->|No| F2[Usa precio calculado]
    F --> G[Subtotal general = suma de líneas]
    F2 --> G
    G --> H{Método de pago?}
    H -->|Efectivo| I["Total = Subtotal"]
    H -->|Tarjeta| J["Total = Subtotal × 1.10"]
    I --> K[Muestra total final]
    J --> K
```

---

## Resumen: 8 Casos de Uso del Sistema

| ID | Trigger | Módulo Afectado | Criticidad |
|----|---------|----------------|-----------|
| CU-SIS-001 | Acceso a paciente | Historia Clínica | 🔴 Alta |
| CU-SIS-002 | Crear odontograma | Odontograma | 🔴 Alta |
| CU-SIS-003 | Guardar factura | Sesiones | 🟡 Media |
| CU-SIS-004 | Editar detalle factura | Facturación | 🔴 Alta |
| CU-SIS-005 | Cambiar método pago | Facturación | 🟡 Media |
| CU-SIS-006 | Registrar abono | Cobros | 🔴 Alta |
| CU-SIS-007 | Inicio de mes | Finanzas | 🟢 Baja |
| CU-SIS-008 | Timeout JWT | Autenticación | 🟡 Media |
