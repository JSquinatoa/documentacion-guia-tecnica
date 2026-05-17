# 👩‍💼 Casos de Uso — Actor: Asistente / Recepcionista

> **Rol:** Operaciones de recepción y soporte administrativo.  
> **Autenticación:** JWT con rol `ASISTENTE`  
> **Restricción:** Sin acceso a módulos de Finanzas, Dashboard, Administración de catálogos ni Historia Clínica (escritura).

---

## Alcance del Actor

```mermaid
graph TB
    AST(("👩‍💼 Asistente"))

    AST --> AUT[Autenticación]
    AST --> PAC[Pacientes]
    AST --> FAC[Facturación]
    AST --> COB[Cobros y Abonos]
    AST --> PRE[Presupuestos]

    style AUT fill:#4a9eff
    style PAC fill:#4a9eff
    style FAC fill:#4a9eff
    style COB fill:#4a9eff
    style PRE fill:#4a9eff
```

### Módulos Bloqueados

| Módulo | Razón del Bloqueo |
|--------|------------------|
| Historia Clínica | Solo el doctor registra diagnósticos y formularios clínicos |
| Odontograma | Requiere criterio clínico profesional |
| Sesiones Clínicas | Se generan automáticamente; la asistente solo ve lo permitido por facturación |
| Finanzas | Información financiera sensible, restringida al administrador |
| Dashboard | Métricas financieras y estratégicas del negocio |
| Administración | Configuración de catálogos y parámetros del sistema |
| Certificados | Documento médico-legal que requiere firma del doctor |

---

## 1. Módulo: Autenticación

```mermaid
graph LR
    A(("👩‍💼 Asistente")) --> CU1["CU-AUT-001<br/>Iniciar Sesión"]
    A --> CU2["CU-AUT-002<br/>Cerrar Sesión"]
    A --> CU3["CU-AUT-003<br/>Cambiar Contraseña"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-AUT-001 | Iniciar Sesión | Ingresa credenciales. El sistema genera JWT con rol `ASISTENTE` y carga la interfaz con menú restringido (sin Finanzas, Dashboard ni Administración). |
| CU-AUT-002 | Cerrar Sesión | Cierra sesión manualmente o por expiración de inactividad. |
| CU-AUT-003 | Cambiar Contraseña | Cambia su propia contraseña validando la anterior. No puede modificar datos de otros usuarios. |

---

## 2. Módulo: Pacientes

```mermaid
graph LR
    A(("👩‍💼 Asistente")) --> CU1["CU-PAC-001<br/>Registrar Paciente"]
    A --> CU2["CU-PAC-002<br/>Buscar Paciente"]
    A --> CU3["CU-PAC-004<br/>Actualizar Datos"]
    A --> CU7["CU-PAC-007<br/>Ver Resumen Paciente"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-PAC-001 | Registrar Paciente | Ingresa datos maestros del nuevo paciente. Misma funcionalidad que el administrador. |
| CU-PAC-002 | Buscar Paciente | Busca por cédula o nombre. Ve datos básicos y estado. |
| CU-PAC-004 | Actualizar Datos de Contacto | Modifica teléfono, email, dirección. No puede inactivar/reactivar pacientes. |
| CU-PAC-007 | Ver Resumen del Paciente | Vista limitada: solo datos de contacto y facturas/cobros. No ve historias clínicas ni odontogramas detallados. |

---

## 3. Módulo: Facturación

```mermaid
graph LR
    A(("👩‍💼 Asistente")) --> CU1["CU-FAC-001<br/>Crear Factura"]
    A --> CU2["CU-FAC-002<br/>Seleccionar Procedimientos"]
    A --> CU4["CU-FAC-004<br/>Aplicar Método de Pago"]
    A --> CU5["CU-FAC-005<br/>Ver Historial Facturas"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-FAC-001 | Crear Factura | Selecciona paciente y crea factura con líneas de detalle. La asistente NO puede modificar precios (CU-FAC-003 bloqueado). |
| CU-FAC-002 | Seleccionar Procedimientos y Piezas | Agrega procedimientos del catálogo y piezas dentales a la factura. Los precios se calculan automáticamente. |
| CU-FAC-004 | Aplicar Método de Pago | Selecciona efectivo o tarjeta. El recargo se aplica automáticamente. |
| CU-FAC-005 | Ver Historial de Facturas | Ve las facturas emitidas. Puede filtrar por paciente y fecha. |

> ⚠️ **CU-FAC-003 (Modificar Precio) y CU-FAC-006 (Exportar PDF):** Bloqueados para la asistente.

---

## 4. Módulo: Cobros y Abonos

```mermaid
graph LR
    A(("👩‍💼 Asistente")) --> CU1["CU-COB-001<br/>Ver Estado de Cuenta"]
    A --> CU2["CU-COB-002<br/>Registrar Abono"]
    A --> CU3["CU-COB-003<br/>Ver Historial Abonos"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-COB-001 | Ver Estado de Cuenta | Consulta las facturas de un paciente y su estado de pago (pagada, pendiente, parcial). |
| CU-COB-002 | Registrar Abono | Registra un pago parcial o total contra una factura pendiente. El sistema actualiza automáticamente el saldo. |
| CU-COB-003 | Ver Historial de Abonos | Lista todos los pagos realizados a una factura con fechas y montos. |

---

## 5. Módulo: Presupuestos

```mermaid
graph LR
    A(("👩‍💼 Asistente")) --> CU1["CU-PRE-001<br/>Crear Presupuesto Simple"]
    A --> CU2["CU-PRE-002<br/>Crear Presupuesto Compuesto"]
    A --> CU4["CU-PRE-004<br/>Ver Presupuestos"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-PRE-001 | Crear Presupuesto Simple | Genera cotización de 3 columnas para un paciente (potencial o registrado). |
| CU-PRE-002 | Crear Presupuesto Compuesto | Versión completa con detalle extendido. |
| CU-PRE-004 | Ver Historial de Presupuestos | Lista presupuestos creados, filtrables por fecha y nombre. |

> ⚠️ **CU-PRE-003 (Editar Valores) y CU-PRE-005 (Exportar PDF):** Bloqueados para la asistente. Solo el doctor modifica precios y genera documentos oficiales.

---

## Resumen Comparativo de Permisos

| Caso de Uso | Admin ✅ | Asistente |
|-------------|---------|-----------|
| Iniciar/Cerrar Sesión | ✅ | ✅ |
| Gestionar Usuarios | ✅ | ❌ |
| Registrar Paciente | ✅ | ✅ |
| Inactivar/Reactivar Paciente | ✅ | ❌ |
| Crear Historia Clínica | ✅ | ❌ |
| Crear Odontograma | ✅ | ❌ |
| Crear Factura | ✅ | ✅ |
| Modificar Precio en Factura | ✅ | ❌ |
| Registrar Abono | ✅ | ✅ |
| Acceder a Finanzas | ✅ | ❌ |
| Ver Dashboard | ✅ | ❌ |
| Crear Certificado | ✅ | ❌ |
| Exportar PDFs | ✅ | ❌ |
| Gestionar Catálogos | ✅ | ❌ |
| Crear Presupuesto | ✅ | ✅ |
| Editar Precios Presupuesto | ✅ | ❌ |
