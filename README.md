# Motor de Liquidación de Nómina (Payroll Engine) en COBOL

## 📋 Descripción del Proyecto
Este sistema es un **Motor de Procesamiento Batch** desarrollado en **COBOL**, diseñado para realizar la liquidación masiva de haberes mensuales. Simula el proceso crítico ("Core Bancario") de cruzar una base de datos maestra de empleados con un archivo transaccional de novedades para calcular el sueldo neto con precisión financiera.

A diferencia de programas simples, este motor implementa lógica de **Balance Line** (Cruce de Ficheros) para procesar eficientemente miles de registros y múltiples transacciones por empleado en una sola pasada.

## 🚀 Características Técnicas Clave
*   **Aritmética de Alta Precisión:** Uso de variables `COMP-3` (Packed Decimal) para garantizar cálculos monetarios exactos sin errores de redondeo de punto flotante.
*   **Algoritmo Balance Line:** Lógica avanzada de coincidencia de claves (Master vs. Transaction) que permite manejar:
    *   Empleados sin novedades (pago base).
    *   Empleados con múltiples novedades (acumulación de devengos/deducciones).
    *   Novedades huérfanas (detección de errores de integridad referencial).
*   **Validación de Reglas de Negocio:**
    *   Control de estado del empleado (Activo/Suspendido).
    *   Auditoría de saldos negativos.
*   **Manejo de Archivos:** Organización `LINE SEQUENTIAL` para facilitar la interoperabilidad con otros sistemas (Python, Excel, etc.).

## 📂 Estructura del Proyecto

```text
D:\cb\cobol-planillas\
── data/                  # Archivos de entrada y salida (Simulación de BBDD)
   ── MAESTRO_EMPLEADOS.DAT    # Datos fijos y Salario Base
   ── NOVEDADES_MES.DAT        # Transacciones (Bonos, Faltas)
   ── PLANILLA_LIQUIDADA_V2.DAT # [OUTPUT] Resultado del cálculo
   ── ERRORES_NOMINA_V2.LOG     # [OUTPUT] Reporte de inconsistencias
── src/                   # Código Fuente
   ── NOMINA.cbl               # Programa principal (Payroll Engine)
   ── generar_datos.py         # Script auxiliar para generar data de prueba
── scripts/               # Automatización
   ── ejecutar_nomina.bat      # Pipeline de compilación y ejecución
── README.md              # Documentación
```

## ⚙️ Lógica de Cálculo
El motor no solo imprime datos; realiza la siguiente operación aritmética en tiempo real para cada empleado activo:

$$ 
\text{Neto a Pagar} = \text{Salario Base} + \sum(\text{Devengos}) - \sum(\text{Deducciones}) 
$$ 

### Ejemplo de Caso de Prueba (Juan Perez)
1.  **Input Maestro:** Salario Base = $2,500.00
2.  **Input Novedades:**
    *   Bono de Desempeño ('D'): +$500.00
    *   Seguro Médico ('R'): -$100.00
3.  **Cálculo Interno:** $2,500 + $500 - $100
4.  **Output Final:** **$2,900.00**

## 🛠️ Cómo Ejecutar el Proyecto

### Prerrequisitos
*   **GnuCOBOL** (Compilador `cobc` en el PATH).
*   **Python 3.x** (Para regenerar datos de prueba limpios).

### Pasos
1.  **Generar Datos de Prueba:**
    Ejecuta el script de Python para crear los archivos `.DAT` con la alineación de columnas perfecta.
    ```powershell
    python src/generar_datos.py
    ```

2.  **Ejecutar el Pipeline:**
    Usa el script automatizado para compilar y correr el motor.
    ```powershell
    .\scripts\ejecutar_nomina.bat
    ```

3.  **Ver Resultados:**
    El script mostrará en pantalla el contenido de `PLANILLA_LIQUIDADA_V2.DAT` y `ERRORES_NOMINA_V2.LOG`.
