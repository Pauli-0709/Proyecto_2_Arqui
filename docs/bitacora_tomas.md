# AC3 Bitácora de aprendizaje

Estudiante: Tomás Campos
Fecha de redacción: 28 de noviembre de 2026

Tiempo personal aproximado de E5: 3 horas en total, sin desglose por sesión.

## Semanas 1 y 2

No conservo entradas personales verificables para estas semanas.

## 22/11/2026 Poner en marcha el entorno

Práctica guiada. Usé Ubuntu/WSL, comprobé Docker, descargué la imagen y ejecuté las validaciones de falso compartido y GEMM paralelo.

Resultado: Las pruebas pequeñas permitieron comprobar el programa antes de medir los tamaños oficiales.

Evidencia: Resultados de validación y comandos de la sesión inicial.

## 22/11/2026 Entender un fallo al terminar GEMM

Depuración. Revisé run.log: GEMM imprimía CHECK=PASS, pero Ruby abortaba durante exitGroupFunc. Apliqué con apoyo una salida explícita del simulador y repetí las pruebas.

Resultado: Distinguí un cálculo correcto de una simulación que termina correctamente. MESI y MOESI finalizaron con código cero.

Evidencia: Corrección local 30478de; integración posterior del equipo cf25979.

## 24/11/2026 Organizar y publicar los resultados

Práctica y revisión de Git. Separé la rama de evidencias de la entrega resumida y publiqué tres CSV y cuatro PNG en main.

Resultado: Aprendí a diferenciar archivos locales, commit, rama remota y contenido publicado en main.

Evidencia: Commit bebeeda y carpeta results/e5.

## 26/11/2026 Repetir las mediciones con el procedimiento actualizado

Coordinación con el equipo y ejecución práctica. Revisé los cambios de E5 y usé reproducir_e5.sh desde una copia actualizada del repositorio.

Resultado: La ejecución terminó con 21 validaciones nativas, 6 Ruby y 56 corridas válidas. Los resultados nuevos se guardaron en .local/e5.BEIQhA.

Evidencia: Scripts del equipo; salida REPRODUCCION_E5_OK y commit a6936ef.

## 26/11/2026 Interpretar los contadores de coherencia

Consulta del código y contraste de datos. Revisé transiciones de MESI/MOESI y el cálculo de la latencia en Sequencer.cc. Usé el analizador actualizado del equipo.

Resultado: Aprendí que Inv::total no cubre todas las invalidaciones y que la latencia está en ciclos del secuenciador Ruby.

Evidencia: scripts/analizar_e5.py; CSV y estados de los archivos SLICC.

## 26/11/2026 Completar la evidencia que pidió el equipo

Revisión con un compañero. Incorporé las corridas nuevas y después las carpetas de compilación, entorno y validación de esa misma ejecución.

Resultado: La entrega permite relacionar resultados con configuración, comandos y hashes; no se limita a los gráficos.

Evidencia: Commits b9907eb y 6a63618; las siete carpetas de results/e5.

## 28/11/2026 Ordenar mi aprendizaje individual

Revisión de evidencias. Contrasté los documentos del equipo, el formato de coevaluación y mis registros para preparar este balance.

Resultado: Separé los aportes ejecutados personalmente de los programas y mejoras compartidos por el equipo.

Evidencia: Este registro y los documentos AC1, AC2 y AC4.

## Apoyo utilizado y verificación

Utilicé herramientas de IA como apoyo para entender comandos, revisar errores, preparar borradores de scripts y ordenar la redacción. Ejecuté las simulaciones personalmente en WSL y verifiqué sus salidas. El procedimiento final utilizó los programas y scripts compartidos por el equipo.

Evidencias: https://github.com/Pauli-0709/Proyecto_2_Arqui/tree/main/results/e5
