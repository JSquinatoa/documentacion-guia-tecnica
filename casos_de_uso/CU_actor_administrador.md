# 🩺 Casos de Uso — Actor: Odontólogo Administrador

> **Rol:** Acceso completo al sistema. Gestión clínica, financiera y de configuración.  
> **Autenticación:** JWT con rol `ADMIN` o `DOCTOR`  
> **Restricción:** Ninguna. Acceso total a todos los módulos.

---

## Diagrama General

```mermaid
graph TB
    ADM(("🩺 Odontólogo<br/>Administrador"))

    ADM --> AUT[Autenticación]
    ADM --> PAC[Pacientes]
    ADM --> HCL[Historia Clínica]
    ADM --> ODO[Odontograma]
    ADM --> FAC[Facturación]
    ADM --> SES[Sesiones Clínicas]
    ADM --> COB[Cobros y Abonos]
    ADM --> FIN[Finanzas]
    ADM --> PRE[Presupuestos]
    ADM --> CER[Certificados]
    ADM --> DSH[Dashboard]
    ADM --> ADMM[Administración]
```

---

## 1. Módulo: Autenticación

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-AUT-001<br/>Iniciar Sesión"]
    A --> CU2["CU-AUT-002<br/>Cerrar Sesión"]
    A --> CU3["CU-AUT-003<br/>Cambiar Contraseña"]
    A --> CU4["CU-AUT-004<br/>Gestionar Usuarios"]
    A --> CU5["CU-AUT-005<br/>Asignar Rol"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-AUT-001 | Iniciar Sesión | El administrador ingresa email y contraseña. El sistema valida credenciales, genera un token JWT con rol y permisos, y redirige al dashboard. |
| CU-AUT-002 | Cerrar Sesión | Invalida el token JWT actual y redirige a la pantalla de login. Se ejecuta también por inactividad (jornada laboral). |
| CU-AUT-003 | Cambiar Contraseña | Permite al administrador cambiar su contraseña actual validando la anterior. |
| CU-AUT-004 | Gestionar Usuarios | CRUD de usuarios del sistema: crear doctores y asistentes, activar/inactivar cuentas, asignar firma y sello digital. |
| CU-AUT-005 | Asignar Rol | Asigna o modifica el rol de un usuario existente (Admin, Doctor, Asistente). Los permisos se aplican inmediatamente. |

---

## 2. Módulo: Pacientes

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-PAC-001<br/>Registrar Paciente"]
    A --> CU2["CU-PAC-002<br/>Buscar Paciente"]
    A --> CU3["CU-PAC-003<br/>Ver Perfil Completo"]
    A --> CU4["CU-PAC-004<br/>Actualizar Datos"]
    A --> CU5["CU-PAC-005<br/>Inactivar Paciente"]
    A --> CU6["CU-PAC-006<br/>Reactivar Paciente"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-PAC-001 | Registrar Paciente | Ingresa datos maestros: cédula, nombres, apellidos, teléfono, email, fecha de nacimiento, sexo. El sistema valida la cédula ecuatoriana y verifica que no exista duplicado. |
| CU-PAC-002 | Buscar Paciente | Búsqueda por cédula, nombre o apellido. Retorna lista filtrada con datos básicos y estado (activo/inactivo). |
| CU-PAC-003 | Ver Perfil Completo | Vista unificada del paciente con acceso a: historias clínicas, odontogramas, sesiones, cobros, facturas. Cada sección filtrable por año. |
| CU-PAC-004 | Actualizar Datos de Contacto | Modifica teléfono, email, dirección, ocupación. Los datos clínicos históricos NO se modifican. |
| CU-PAC-005 | Inactivar Paciente | Marca al paciente como inactivo (borrado lógico). No elimina datos. El paciente deja de aparecer en búsquedas predeterminadas. |
| CU-PAC-006 | Reactivar Paciente | Restaura un paciente inactivo a estado activo con todos sus datos históricos intactos. |

---

## 3. Módulo: Historia Clínica

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-HCL-001<br/>Crear Historia Clínica"]
    A --> CU2["CU-HCL-002<br/>Ver Historia Clínica"]
    A --> CU3["CU-HCL-003<br/>Ver Historial por Años"]
    A --> CU4["CU-HCL-004<br/>Capturar Firma Digital"]
    A --> CU5["CU-HCL-005<br/>Exportar Historia a PDF"]
    A --> CU6["CU-HCL-006<br/>Gestionar Plantillas"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-HCL-001 | Crear Historia Clínica | Selecciona un paciente y la plantilla vigente (Form 033). El sistema renderiza dinámicamente el formulario. El doctor completa las respuestas y firma. Se almacena como JSON vinculado a la versión de la plantilla. |
| CU-HCL-002 | Ver Historia Clínica | Muestra las respuestas de una historia clínica específica renderizándolas según la plantilla con la que fue creada. Solo lectura. |
| CU-HCL-003 | Ver Historial por Años | Lista todas las historias clínicas de un paciente ordenadas cronológicamente. Permite filtrar por año para ver la evolución clínica. |
| CU-HCL-004 | Capturar Firma Digital | Al finalizar el formulario, el paciente firma en un canvas HTML5. Se muestra el consentimiento legal en rojo. La firma se guarda como imagen única e irrepetible para esa historia. |
| CU-HCL-005 | Exportar Historia a PDF | Genera un PDF del formulario completo incluyendo respuestas, odontograma renderizado, firma del paciente y sello/firma del doctor. |
| CU-HCL-006 | Gestionar Plantillas de Formulario | Crea nuevas versiones de la plantilla del formulario 033. Agrega, elimina o modifica campos. Solo la última versión queda vigente. Las historias anteriores mantienen su versión original. |

---

## 4. Módulo: Odontograma

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-ODO-001<br/>Crear Odontograma"]
    A --> CU2["CU-ODO-002<br/>Ver Odontograma"]
    A --> CU3["CU-ODO-003<br/>Comparar Odontogramas"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-ODO-001 | Crear Odontograma | Dentro de una historia clínica, registra el estado dental del paciente. Selecciona piezas (1-32 permanentes, 51-85 temporales), caras dentales (vestibular, palatino, mesial, distal, oclusal) y asigna símbolos del catálogo con colores (azul=realizado, rojo=patología). |
| CU-ODO-002 | Ver Odontograma | Visualiza el odontograma de una historia clínica específica en modo solo lectura, con la simbología y colores aplicados. |
| CU-ODO-003 | Comparar Odontogramas | Permite ver lado a lado odontogramas de diferentes años del mismo paciente para evaluar evolución clínica. |

---

## 5. Módulo: Facturación

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-FAC-001<br/>Crear Factura"]
    A --> CU2["CU-FAC-002<br/>Seleccionar Procedimientos"]
    A --> CU3["CU-FAC-003<br/>Modificar Precio"]
    A --> CU4["CU-FAC-004<br/>Aplicar Método de Pago"]
    A --> CU5["CU-FAC-005<br/>Ver Historial de Facturas"]
    A --> CU6["CU-FAC-006<br/>Exportar Factura PDF"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-FAC-001 | Crear Factura | Selecciona un paciente por cédula (autocompletado de datos). Agrega líneas de detalle con procedimientos y piezas dentales. |
| CU-FAC-002 | Seleccionar Procedimientos y Piezas | Para cada línea de factura, selecciona un procedimiento del catálogo y una o varias piezas dentales. El precio se calcula automáticamente (precio × cantidad de piezas). |
| CU-FAC-003 | Modificar Precio de Línea | Permite alterar el precio unitario de una línea específica (descuentos, cortesías). Los cálculos se recalculan automáticamente. |
| CU-FAC-004 | Aplicar Método de Pago | Selecciona entre efectivo o tarjeta. Si es tarjeta, el sistema agrega automáticamente un recargo del 10% al total. |
| CU-FAC-005 | Ver Historial de Facturas | Lista todas las facturas del sistema con filtros por: paciente, fecha, estado (pagada/pendiente/parcial), año. |
| CU-FAC-006 | Exportar Factura a PDF | Genera un PDF con encabezado, detalle de procedimientos, piezas, totales, método de pago, firma y sello del doctor. |

---

## 6. Módulo: Sesiones Clínicas

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-SES-001<br/>Ver Sesiones del Paciente"]
    A --> CU2["CU-SES-002<br/>Agregar Archivos a Sesión"]
    A --> CU3["CU-SES-003<br/>Ver Detalle de Sesión"]
    A --> CU4["CU-SES-004<br/>Filtrar Sesiones"]
    A --> CU5["CU-SES-005<br/>Exportar Sesiones PDF"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-SES-001 | Ver Sesiones del Paciente | Lista cronológica de todas las sesiones clínicas (auto-generadas por facturación). Muestra procedimiento, diagnóstico, fecha y doctor responsable. |
| CU-SES-002 | Agregar Archivos a Sesión | Sube fotos de progreso (implantes, ortodoncia), radiografías o PDFs complementarios. Los archivos quedan vinculados a la sesión específica. |
| CU-SES-003 | Ver Detalle de Sesión | Muestra toda la información de una sesión: procedimiento, piezas, diagnóstico CIE, complicaciones, archivos adjuntos, firma y sello del doctor. |
| CU-SES-004 | Filtrar Sesiones | Filtra sesiones por: rango de fechas, tipo de procedimiento, código de diagnóstico. |
| CU-SES-005 | Exportar Sesiones a PDF | Genera un reporte PDF con las sesiones filtradas, incluyendo imágenes adjuntas. Filtrable por año. |

---

## 7. Módulo: Cobros y Abonos

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-COB-001<br/>Ver Estado de Cuenta"]
    A --> CU2["CU-COB-002<br/>Registrar Abono"]
    A --> CU3["CU-COB-003<br/>Ver Historial de Abonos"]
    A --> CU4["CU-COB-004<br/>Filtrar por Año"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-COB-001 | Ver Estado de Cuenta | Dentro del perfil del paciente, muestra todas las facturas con: total, abonado, saldo pendiente, estado. Incluye totalizador general. Filtrable por año. |
| CU-COB-002 | Registrar Abono | Selecciona una factura pendiente y registra un pago parcial o total. Actualiza automáticamente el saldo y el estado de la factura. |
| CU-COB-003 | Ver Historial de Abonos | Lista todos los abonos realizados a una factura específica con fechas, montos y método de pago. |
| CU-COB-004 | Filtrar Facturas por Año | Por defecto muestra el año actual. Permite seleccionar otro año o ver todas las facturas históricas del paciente. |

---

## 8. Módulo: Finanzas (Solo Administrador)

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-FIN-001<br/>Registrar Capital"]
    A --> CU2["CU-FIN-002<br/>Registrar Gasto"]
    A --> CU3["CU-FIN-003<br/>Gestionar Categorías"]
    A --> CU4["CU-FIN-004<br/>Configurar Gastos Recurrentes"]
    A --> CU5["CU-FIN-005<br/>Ver Flujo de Caja"]
    A --> CU6["CU-FIN-006<br/>Ver Reporte Mensual"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-FIN-001 | Registrar Capital | Registra entradas de capital: inversión inicial, inyección de fondos, retiro. Se almacena con mes, año y descripción. |
| CU-FIN-002 | Registrar Gasto | Registra un gasto manual seleccionando categoría, monto, fecha y descripción. |
| CU-FIN-003 | Gestionar Categorías de Gasto | CRUD de categorías dinámicas: suministros, mantenimiento, arriendo, sueldos, servicios básicos, etc. Marca si es recurrente. |
| CU-FIN-004 | Configurar Gastos Recurrentes | Define gastos que se auto-registran cada mes (arriendo, sueldos). Configura monto y categoría. El sistema los crea automáticamente. |
| CU-FIN-005 | Ver Flujo de Caja | Tabla resumen: Capital + Ingresos (facturas pagadas) − Gastos = Utilidad Neta. Filtrable por mes y año. |
| CU-FIN-006 | Ver Reporte Mensual/Anual | Reporte detallado con desglose de ingresos por procedimiento, gastos por categoría, y utilidad comparativa mes a mes. |

---

## 9. Módulo: Presupuestos

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-PRE-001<br/>Crear Presupuesto Simple"]
    A --> CU2["CU-PRE-002<br/>Crear Presupuesto Compuesto"]
    A --> CU3["CU-PRE-003<br/>Editar Valores"]
    A --> CU4["CU-PRE-004<br/>Ver Presupuestos"]
    A --> CU5["CU-PRE-005<br/>Exportar PDF"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-PRE-001 | Crear Presupuesto Simple | Genera una cotización con 3 columnas (procedimiento, pieza, valor). Se asigna a un nombre de paciente (no necesariamente registrado). |
| CU-PRE-002 | Crear Presupuesto Compuesto | Versión extendida con columnas adicionales: cantidad de piezas, precio unitario, subtotal por línea, total general. |
| CU-PRE-003 | Editar Valores en Línea | Los precios son editables directamente en la tabla (tipo Excel). Los cálculos se recalculan en tiempo real. |
| CU-PRE-004 | Ver Historial de Presupuestos | Lista todos los presupuestos creados con filtro por fecha y nombre del paciente. |
| CU-PRE-005 | Exportar Presupuesto a PDF | Genera un PDF profesional con encabezado del consultorio, detalle del presupuesto y totales. Listo para enviar al paciente. |

---

## 10. Módulo: Certificados

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-CER-001<br/>Crear Certificado"]
    A --> CU2["CU-CER-002<br/>Exportar PDF"]
    A --> CU3["CU-CER-003<br/>Ver Historial"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-CER-001 | Crear Certificado Médico | Selecciona paciente por cédula/nombre (autocompletado), elige procedimiento del catálogo, redacta contenido del certificado. Se vincula al doctor que lo emite. |
| CU-CER-002 | Exportar Certificado a PDF | Genera un PDF con membrete del consultorio, datos del paciente, procedimiento, contenido, fecha, firma y sello del doctor. |
| CU-CER-003 | Ver Historial de Certificados | Lista certificados emitidos filtrable por paciente y fecha. |

---

## 11. Módulo: Dashboard y Estadísticas

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-DSH-001<br/>Ver KPIs Principales"]
    A --> CU2["CU-DSH-002<br/>Ver Procedimientos Frecuentes"]
    A --> CU3["CU-DSH-003<br/>Ver Procedimientos Rentables"]
    A --> CU4["CU-DSH-004<br/>Ver Total Pacientes"]
    A --> CU5["CU-DSH-005<br/>Filtrar por Periodo"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-DSH-001 | Ver KPIs Principales | Tarjetas resumen: Ingreso Bruto, Gastos Totales, Utilidad Neta del periodo seleccionado. Por defecto: mes actual. |
| CU-DSH-002 | Ver Procedimientos Más Frecuentes | Gráfico de barras/pastel con los procedimientos más realizados. Filtrable por mes/año. |
| CU-DSH-003 | Ver Procedimientos Más Rentables | Gráfico que muestra qué procedimientos generan más ingresos al consultorio. |
| CU-DSH-004 | Ver Total de Pacientes | Contador de pacientes atendidos en el periodo, con comparativa mes anterior y mismo mes del año anterior. |
| CU-DSH-005 | Filtrar por Periodo | Permite cambiar entre: mes actual, año actual, rango personalizado. Todos los gráficos y KPIs se actualizan. |

---

## 12. Módulo: Administración y Catálogos

```mermaid
graph LR
    A(("🩺 Admin")) --> CU1["CU-ADM-001<br/>Gestionar Procedimientos"]
    A --> CU2["CU-ADM-002<br/>Gestionar Símbolos"]
    A --> CU3["CU-ADM-003<br/>Gestionar Firma y Sello"]
    A --> CU4["CU-ADM-004<br/>Configurar Método Pago"]
```

| ID | Caso de Uso | Descripción |
|----|-------------|-------------|
| CU-ADM-001 | Gestionar Catálogo de Procedimientos | CRUD de procedimientos odontológicos: código CIE, nombre, descripción, precio base. Activar/inactivar sin eliminar. |
| CU-ADM-002 | Gestionar Catálogo de Símbolos | CRUD de símbolos del odontograma: nombre, código, color hexadecimal, tipo (patología/tratamiento). Escalable. |
| CU-ADM-003 | Gestionar Firma y Sello del Doctor | Cada doctor sube su firma digital y sello como imagen. Se usan automáticamente en sesiones, facturas, certificados y PDFs. |
| CU-ADM-004 | Configurar Recargo por Tarjeta | Permite modificar el porcentaje de recargo aplicado al pago con tarjeta (por defecto 10%). |
