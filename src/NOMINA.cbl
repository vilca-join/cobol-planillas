       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOMINA.
       AUTHOR. GEMINI-CLI.
       *>----------------------------------------------------------------*
       *> SISTEMA DE LIQUIDACION DE HABERES (PAYROLL ENGINE)
       *> PROCESO: BALANCE LINE (MAESTRO VS NOVEDADES)
       *> OBJETIVO: CALCULAR SUELDO NETO BASADO EN TRANSACCIONES
       *>----------------------------------------------------------------*

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARCHIVO-MAESTRO 
           ASSIGN TO '..\data\MAESTRO_EMPLEADOS.DAT'
               ORGANIZATION IS LINE SEQUENTIAL.

           SELECT ARCHIVO-NOVEDADES 
           ASSIGN TO '..\data\NOVEDADES_MES.DAT'
               ORGANIZATION IS LINE SEQUENTIAL.

           SELECT ARCHIVO-PLANILLA 
           ASSIGN TO '..\data\PLANILLA_LIQUIDADA.DAT'
               ORGANIZATION IS LINE SEQUENTIAL.

           SELECT ARCHIVO-ERRORES 
           ASSIGN TO '..\data\ERRORES_NOMINA.LOG'
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.

       FD  ARCHIVO-MAESTRO.
       01  REG-MAESTRO.
           05 M-ID              PIC 9(5).
           05 M-NOMBRE          PIC X(20).
           05 M-SALARIO-BASE    PIC 9(7)V99.
           05 M-ESTADO          PIC X(1).
              88 EMPLEADO-ACTIVO VALUE 'A'.
              88 EMPLEADO-BAJA   VALUE 'B'.
              88 EMPLEADO-SUSP   VALUE 'S'.

       FD  ARCHIVO-NOVEDADES.
       01  REG-NOVEDAD.
           05 N-ID              PIC 9(5).
           05 N-TIPO            PIC X(1).
              88 TIPO-DEVENGO    VALUE 'D'.
              88 TIPO-RETENCION  VALUE 'R'.
           05 N-MONTO           PIC 9(7)V99.

       FD  ARCHIVO-PLANILLA.
       01  REG-PLANILLA.
           05 P-ID              PIC 9(5).
           05 P-NOMBRE          PIC X(20).
           05 P-SALARIO-BASE    PIC Z,ZZZ,ZZ9.99.
           05 P-TOTAL-DEVENGOS  PIC Z,ZZZ,ZZ9.99.
           05 P-TOTAL-DEDUC     PIC Z,ZZZ,ZZ9.99.
           05 P-NETO-PAGAR      PIC Z,ZZZ,ZZ9.99.
           05 P-MENSAJE         PIC X(20).

       FD  ARCHIVO-ERRORES.
       01  REG-ERROR.
           05 E-ID              PIC 9(5).
           05 E-MENSAJE         PIC X(50).

       WORKING-STORAGE SECTION.
       *>----------------------------------------------------------------*
       *> VARIABLES DE CONTROL Y ACUMULADORES (COMP-3 PARA PRECISION)
       *>----------------------------------------------------------------*
       01  WS-FLAGS.
           05 WS-EOF-MAESTRO    PIC X VALUE 'N'.
           05 WS-EOF-NOVEDADES  PIC X VALUE 'N'.

       01  WS-ACUMULADORES.
           05 WS-CALC-DEVENGOS  PIC S9(7)V99 COMP-3 VALUE 0.
           05 WS-CALC-DEDUC     PIC S9(7)V99 COMP-3 VALUE 0.
           05 WS-CALC-NETO      PIC S9(7)V99 COMP-3 VALUE 0.

       01  WS-CONTADORES.
           05 WS-REG-PROCESADOS PIC 9(5) VALUE 0.
           05 WS-ERRORES-ENC    PIC 9(5) VALUE 0.

       01  WS-HIGH-VALUE        PIC 9(5) VALUE 99999.

       *> CLAVES PARA COMPARACION DE BALANCE LINE
       01  WS-KEY-MAESTRO       PIC 9(5).
       01  WS-KEY-NOVEDAD       PIC 9(5).

       PROCEDURE DIVISION.
       000-PRINCIPAL.
           PERFORM 100-INICIALIZAR.
           PERFORM 200-PROCESAR-CICLO
               UNTIL WS-EOF-MAESTRO = 'Y' AND WS-EOF-NOVEDADES = 'Y'.
           PERFORM 300-FINALIZAR.
           STOP RUN.

       100-INICIALIZAR.
           OPEN INPUT ARCHIVO-MAESTRO
                      ARCHIVO-NOVEDADES.
           OPEN OUTPUT ARCHIVO-PLANILLA
                       ARCHIVO-ERRORES.

           PERFORM 110-LEER-MAESTRO.
           PERFORM 120-LEER-NOVEDAD.

       110-LEER-MAESTRO.
           IF WS-EOF-MAESTRO = 'N'
               READ ARCHIVO-MAESTRO INTO REG-MAESTRO
                   AT END
                       MOVE 'Y' TO WS-EOF-MAESTRO
                       MOVE WS-HIGH-VALUE TO WS-KEY-MAESTRO
                   NOT AT END
                       MOVE M-ID TO WS-KEY-MAESTRO
               END-READ
           END-IF.

       120-LEER-NOVEDAD.
           IF WS-EOF-NOVEDADES = 'N'
               READ ARCHIVO-NOVEDADES INTO REG-NOVEDAD
                   AT END
                       MOVE 'Y' TO WS-EOF-NOVEDADES
                       MOVE WS-HIGH-VALUE TO N-ID
                       MOVE WS-HIGH-VALUE TO WS-KEY-NOVEDAD
                   NOT AT END
                       MOVE N-ID TO WS-KEY-NOVEDAD
               END-READ
           END-IF.

       200-PROCESAR-CICLO.
       *>----------------------------------------------------------------*
       *> LOGICA DE BALANCE LINE (MATCHING)
       *>----------------------------------------------------------------*
       *>    DEBUG: MOSTRAR PROGRESO PARA DETECTAR BUCLES
           DISPLAY 'MAESTRO: ' WS-KEY-MAESTRO 
           ' NOVEDAD: ' WS-KEY-NOVEDAD.

           *> SI AMBOS ARCHIVOS TERMINARON, FORZAMOS EL FIN DEL BUCLE
           IF WS-KEY-MAESTRO = WS-HIGH-VALUE AND 
              WS-KEY-NOVEDAD = WS-HIGH-VALUE
               MOVE 'Y' TO WS-EOF-MAESTRO
               MOVE 'Y' TO WS-EOF-NOVEDADES
           ELSE
               IF WS-KEY-MAESTRO = WS-KEY-NOVEDAD
                   PERFORM 210-PROCESAR-MATCH           
               ELSE
                   IF WS-KEY-MAESTRO < WS-KEY-NOVEDAD
                       PERFORM 220-PROCESAR-SOLO-MAESTRO
                   ELSE
                       PERFORM 230-PROCESAR-ERROR-HUERFANO
                   END-IF
               END-IF
           END-IF.

       210-PROCESAR-MATCH.
           MOVE 0 TO WS-CALC-DEVENGOS.
           MOVE 0 TO WS-CALC-DEDUC.

           PERFORM UNTIL WS-KEY-NOVEDAD NOT = WS-KEY-MAESTRO
               IF TIPO-DEVENGO
                   ADD N-MONTO TO WS-CALC-DEVENGOS
               ELSE
                   IF TIPO-RETENCION
                       ADD N-MONTO TO WS-CALC-DEDUC
                   END-IF
               END-IF
               PERFORM 120-LEER-NOVEDAD
           END-PERFORM.

           PERFORM 250-ESCRIBIR-PLANILLA.
           PERFORM 110-LEER-MAESTRO.

       220-PROCESAR-SOLO-MAESTRO.
           MOVE 0 TO WS-CALC-DEVENGOS.
           MOVE 0 TO WS-CALC-DEDUC.
           PERFORM 250-ESCRIBIR-PLANILLA.
           PERFORM 110-LEER-MAESTRO.

       230-PROCESAR-ERROR-HUERFANO.
           MOVE N-ID TO E-ID.
           MOVE 'ERROR: NOVEDAD SIN EMPLEADO ASOCIADO' TO E-MENSAJE.
           WRITE REG-ERROR.
           ADD 1 TO WS-ERRORES-ENC.
           PERFORM 120-LEER-NOVEDAD.

       250-ESCRIBIR-PLANILLA.
           IF EMPLEADO-ACTIVO
               COMPUTE WS-CALC-NETO = M-SALARIO-BASE
                                    + WS-CALC-DEVENGOS
                                    - WS-CALC-DEDUC

               MOVE M-ID           TO P-ID
               MOVE M-NOMBRE       TO P-NOMBRE
               MOVE M-SALARIO-BASE TO P-SALARIO-BASE
               MOVE WS-CALC-DEVENGOS TO P-TOTAL-DEVENGOS
               MOVE WS-CALC-DEDUC  TO P-TOTAL-DEDUC
               MOVE WS-CALC-NETO   TO P-NETO-PAGAR
               MOVE SPACES         TO P-MENSAJE

               IF WS-CALC-NETO < 0
                   MOVE 'ERROR: SALDO NEGATIVO' TO E-MENSAJE
                   MOVE M-ID TO E-ID
                   WRITE REG-ERROR
                   MOVE 'REVISAR LOG ERRORES' TO P-MENSAJE
               END-IF

               WRITE REG-PLANILLA
               ADD 1 TO WS-REG-PROCESADOS
           ELSE
               MOVE M-ID           TO P-ID
               MOVE M-NOMBRE       TO P-NOMBRE
               MOVE 0              TO P-NETO-PAGAR
               MOVE 'EMPLEADO INACTIVO' TO P-MENSAJE
               WRITE REG-PLANILLA
           END-IF.

       300-FINALIZAR.
           CLOSE ARCHIVO-MAESTRO
                 ARCHIVO-NOVEDADES
                 ARCHIVO-PLANILLA
                 ARCHIVO-ERRORES.
           DISPLAY '----------------------------------------'.
           DISPLAY 'LIQUIDACION DE NOMINA FINALIZADA'.
           DISPLAY 'EMPLEADOS PROCESADOS: ' WS-REG-PROCESADOS.
           DISPLAY 'ERRORES ENCONTRADOS : ' WS-ERRORES-ENC.
           DISPLAY '----------------------------------------'.
