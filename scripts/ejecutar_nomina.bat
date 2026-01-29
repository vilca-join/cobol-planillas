@echo off
REM -----------------------------------------------------------
REM SCRIPT DE EJECUCION DE NOMINA (PAYROLL JOB)
REM -----------------------------------------------------------

REM Cambiar al directorio donde se encuentra este script
cd /d "%~dp0"

echo [INFO] Iniciando Compilacion del Motor de Nomina...

REM Compilar el codigo fuente con formato libre (-free)
cobc -x -free -o ..\src\NOMINA.exe ..\src\NOMINA.cbl

IF %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Fallo en la compilacion. Verifique que GnuCOBOL este instalado.
    pause
    exit /b %ERRORLEVEL%
)

echo [INFO] Compilacion Exitosa.
echo [INFO] Ejecutando Liquidacion de Haberes...

REM Ejecutar el programa
..\src\NOMINA.exe

echo.
echo [INFO] Proceso Terminado. Verificando Salida...
echo ---------------------------------------------------------------------
echo PLANILLA LIQUIDADA:
if exist ..\data\PLANILLA_LIQUIDADA.DAT (
    type ..\data\PLANILLA_LIQUIDADA.DAT
) else (
    echo [ALERTA] No se genero el archivo de Planilla.
)
echo.
echo ---------------------------------------------------------------------
echo LOG DE ERRORES:
if exist ..\data\ERRORES_NOMINA.LOG (
    type ..\data\ERRORES_NOMINA.LOG
) else (
    echo [INFO] No hubo errores.
)
echo.
pause
