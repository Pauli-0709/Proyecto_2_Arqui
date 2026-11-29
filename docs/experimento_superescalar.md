# Experimento E2: arquitectura superescalar

## Objetivo

El objetivo principal es el de poder evaluar el efecto del ancho del nucleo O3 y del tamano del ROB sobre el GEMM escalar. Asimismo, analizar
donde se llega a saturar el IPC y sus distintas causas.

## Variables y caracteristicas para el experimento

- Ancho: 1, 2, 4 y 8.
- ROB: 32, 64 y 192 entradas.
- Tamano de las matrices: N=64 y N=128.
- Total: 12 configuraciones por tamano y 24 corridas en total.

N=16 se utiliza únicamente para pruebas iniciales.

## Configuracion utilizada

Archivo y ruta de donde se ubica: configs/configuracion_superescalar.sh.

Se reutiliza el comando configs/deprecated/example/se.py de gem5 24.1.0.1. (Ejemplo de prueba del enunciado)

Asimismo, se modifican conjuntamente el fetchWidth, el decodeWidth, el renameWidth, el dispatchWidth, el issueWidth, el wbWidth y el commitWidth.

Parametros constantes:

- Un nucleo de ArmO3CPU a una frecuencia de 2 GHz.
- IQ de 64 entradas.
- L1I y L1D de 32 KiB y 2 vias.
- L2 de 256 KiB y 8 vias.
- Líneas de cache de 64 bytes.
- Memoria DDR3_1600_8x8 de 512 MiB.
- forwardComSize de 256, esta variable va a ser constante para las 24 corridas.

A su vez, estos valores constantes son decisiones del equipo. Por otra parte, los demas parametros conservan los distintos  valores de gem5 y los
mismos quedan registrados en los archivos config.ini y config.json.

De la misma manera, se utilizan caches clasicas. FInalmente, tambien es importante mencionar que al ejecutar ARM_MESI no implica que esta prueba 
utilice Ruby ni valide una coherencia de multinucleo.

## Comparabilidad

Mantener el mismo programa, datos y opciones de compilacion. Asi como, el desactivar la autovectorizacion y la contraccion de las operaciones flotantes.
Tambien es importante el no modificar las caches, la frecuencia ni el IQ entre las distintas configuraciones.

## Región de interes

Es importante mencionar que las metricas deben corresponder a la region delimitada por m5_reset_stats() y m5_dump_stats().

A su vez, con el programa actual y sin volcados adicionales, el primer bloque de estadísticas corresponde y refleja al volcado de la ROI. Asimismo,
el volcado final puede incluir la verificacióo posterior.

Finalmente, es importante indicar que el reiniciar las diversas estadisticas no vacía las caches.

## Ejecucion de una configuracion

Dentro del Docker:

```bash
cd /work
bash scripts/ejecutar_superescalar.sh \
    16 2 64 \
    results/validation/superescalar_n16_ancho2_rob64
```

Asimismo, este comando corresponde a la prueba inicial con un tamano de N=16. A su vez, si la carpeta de salida ya existe, el script se detiene 
para evitar sobreescribi dicha carpeta. 

NOTA IMPORTANTE: para poder repetir esta prueba se debe utilizar una carpeta de salida nueva, si asi se requiere.

## Ejecucion del barrido completo

Los siguientes comandos se ejecutan desde la raiz del repositorio en Ubuntu, fuera del Docker. A su vez, el script arm_env.sh se encarga de 
ejecutar los comandos dentro del docker.

Asimismo, para poder ejecutar o verificar las 12 configuraciones de cada tamano se debe seguir los siguientes comandos:

```bash
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 64 &&
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 128
```

Es importante indicar que cada tamano combina los anchos 1, 2, 4 y 8 con los ROB de 32, 64 y 192 entradas. Las corridas se ejecutan una despues 
de otra.

De la misma manera, es importante indicar que tambien existe la posibilidad de que se puede realizar por bloques de 6 configuraciones:

```bash
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 64 1 2
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 64 4 8
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 128 1 2
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 128 4 8
```

Es importante el tener en cuenta que se debe esperar a que termine cada bloque antes de ejecutar el siguiente. NO ejecutar varios barridos 
simultaneamente en la misma carpeta del repositorio, porque utilizan el mismo ejecutable y genera un error.

A su vez, cuando se verifica el barrido completo de la simulacion realizada, se debe esperar los siguientes mensajes en pantalla:

```text
BLOQUE_COMPLETO N=64 CORRIDAS=12
BLOQUE_COMPLETO N=128 CORRIDAS=12
```

Por otra parte, si una carpeta de resultados ya existe, el script verifica sus archivos sin repetir la simulacion. Si esta carpeta no existe, 
realiza la ejecucion de la corrida y verifica el resultado generado. Asimismo, si encuentra una corrida incompleta o incompatible con los 
archivos actuales, el script la  detiene.

A su vez, como las 24 corridas ya estan publicadas en el repositorio del proyecto, al clonarlo y ejecutar estos comandos se verifican las 
evidencias existentes en el repositorio (pruebas ya realizadas).

Finalmente, para repetir una corrida se debe conservar primero su carpeta fuera de la carpte results/e2/ y volver a ejecutar el bloque 
correspondiente que asi se requiera.

## Regenerar los archivos CSV y las figuras correspondientes con las corridas publicadas

Desde la raiz del repositorio en Ubuntu, ejecutar:

```bash
bash scripts/arm_env.sh bash scripts/reproducir_e2.sh
```

Este script en particular verifica las 24 corridas publicadas y lee sus respectivops archivos `stats.txt` para poder regenerar el CSV de rendimiento.
A su vez, este script tambien usa las muestras de IQ y ROB guardadas en la ruta `results/e2/ocupacion/` para poder regenerar el archivo CSV de ocupacion.
Es importante mencionar que si falta la carpeta de alguna configuracion, ejecuta esa corrida en el simulador gem5.

De la misma manera, los archivos CSV quedan en la ruta `results/e2/summary/` y las figuras respectiva en la ruta `results/e2/figures/`. Finalmente, el
mensaje en pantalla de `REPRODUCCION_E2_OK` confirma que el proceso termino correctamente.

## Regeneracion opcional del experimento E2 desde cero

Desde la raiz del repositorio en Ubuntu, ejecutar:

```bash
bash scripts/arm_env.sh bash scripts/regenerar_e2_desde_cero.sh
```

Es importante mencionar, que cada ejecucion crea una carpeta nueva. Primero se corren las 12 configuraciones para un tamano de N=64 y las
12 para un tamano de N=128. Continuamente se repite cada configuracion para poder medir la ocupacion de la IQ y del ROB en los 1024 ciclos
centrales de la region de interes. En total se van a realizar las 48 ejecuciones de gem5 y todas sus mediciones se generan de nuevo.

Finalmente, la ruta de donde se almacena se imprime al terminar con el mensaje en pantalla de `E2_DESDE_CERO_OK`. Dentro de esa ruta,
`summary/` contiene `e2_metricas.csv` y `e2_ocupacion.csv`, y `figures/` contiene `e2_ipc.png` y `e2_ocupacion.png`.

## Estado de validacion

La configuracion fue validada con GEMM, teniendo en cuenta un N=16, un ancho 2 y un ROB de 64 entradas.

Asimismo, la prueba termino con el esperado mensaje de CHECK=PASS, con 0 errores y un error absoluto maximo igual a 0. Tambien se logro verificar
los parametros del procesador mediante config.ini.

Por otra parte, se generaron dos bloques de estadisticas: en primer lugar, el volcado de la region de interes y en segundo lugar el volcado final.

La evidencia de la prueba se observa en la siguiente ruta:
results/validation/superescalar_n16_ancho2_rob64/

Posteriormente, se aplico forwardComSize=256 para atender el fallo observado durante el primer intento del barrido. Asimsimo, este parametro se
mantuvo constante en las 24 corridas oficiales.

El barrido completo ya fue ejecutado y publicado en el repositorio:

| Tamano de matriz | Configuraciones verificadas |
| --- | --- |
| N=64 | 12 de 12 |
| N=128 | 12 de 12 |
| Total | 24 de 24 |

A su vez, para cada tamano se combinaron los anchos de 1, 2, 4 y 8 con los tamanos del ROB de 32, 64 y 192 entradas.

De la misma manera, las 24 corridas ejecutadas terminaron con CHECK=PASS de forma satisfactoria, 0 errores y una salida normal del simulador. 
Asimismo, se verificaron los anchos del pipeline, el tamano del ROB, la IQ de 64 entradas y forwardComSize=256.

Las evidencias se pueden observar en la siguiente ruta del repositorio:

- results/e2/n64/
- results/e2/n128/

Por otra parte, cada configuracion conserva sus respectivas estadisticas, los archivos config.ini y config.json, el comando utilizado, registros 
de ejecucion y validacion. A su vez, tambien se conservan los hashes, datos de compilacion y copias de la configuracion respectiva y del  script
para cada una de estas.

Es importante mencionar que el fallo de TimeBuffer no volvio a aparecer en las 24 corridas realizadas con el ajuste comentado posteriomente.

Avance del barrido: 24 de 24 corridas verificadas.

## Resultados de rendimiento de E2

El primer analisis se ejecuto para un tamano de N=64 y un ROB de 32 entradas, ademas el subir el ancho de 4 a 8 cambio el IPC de 1.899512 a 1.983104. 
Al mismo tiempo, los bloqueos en el rename por el ROB lleno subieron de un 156030 a un 287389. Asimsimo, al mantener el ancho en 8 y al ampliar el ROB
de 32 a 192, se observo que el IPC subio de 1.983104 a 3.714634. En conclusion para este caso en especifico, el ampliar el ROB permitio poder aprovechar
de mejor manera el nucleo ancho.

El segundo analisis se ejecuto para un tamano de N=128 y un ROB de 64 entradas, ademas al pasar de un ancho de 4 a ancho de 8 se observo un cambio en el
IPC de 1.033379 a 1.033452, esto significa una mejora aproximada de 0.007 %. A su vez, los fallos de L1D fueron de 2168535 y 2168556. En conclusion el 
duplicar el ancho genero muy poco efecto sobre el rendimiento de estas 2 configuraciones en especifico. De la misma manera, los datos son compatibles 
con una presion de la memoria y del ROB. Asimismo se necesitarian mas mediciones adicionales para poder aislar el efecto de cada causa en especifico.

Los saltos que estan comprometidos y mal predichos se mantuvieron en 4169 para las 12 configuraciones ejecutadas en un tamano de N=64 y 
en 16521 para las 12 configuraciones ejecutadas en un tamano de N=128. Finalmente, dentro de cada uno de los tamanos el IPC cambio mientras ese 
conteo permanecio igual o constante.

Por otro lado, para el caso de una matriz con tamano de N=128 y un ROB de 64 entradas, se observo que al pasar de ancho de 4 a ancho de 8, la ocupacion 
media de la IQ bajo desde un 39.10 % a un 38.06 %, mientras que la ocupacion media del ROB subio aproximadamente de un 94.16 % a un 94.65 %. Asimismo, en 
promedio el ROB se mantuvo ocupadas mas de 60 entradas de sus 64 entradas con ambos anchos en cuestion. Ademas, la IQ mantuvo ocupadas cerca de 25 entradas
de sus 64 entradas.

A su vezm, en los 1024 ciclos centrales de la ROI, el ROB fue la estructura que estuvo mas cerca de llenarse. Asimismo, se concluye que el duplicar el ancho
cambio muy poco la ocupacion de ambas estructuras, esto a su vez coincide con el pequeno cambio del IPC medido en la prueba de la ROI completa, de un 1.033379
a un 1.033452. Finalmente, la alta ocupacion del ROB es sumamente compatible con una limitacion de rendimiento aunque cabe recalcar que en esta medicion no
permite identificar una causa unica a este comportamiento.


[CSV de rendimiento](../results/e2/summary/e2_metricas.csv)

[CSV de ocupacion](../results/e2/summary/e2_ocupacion.csv)

![IPC por ancho del nucleo](../results/e2/figures/e2_ipc.png)

![Ocupacion de IQ y ROB](../results/e2/figures/e2_ocupacion.png)

## Incidencia importante para notificar durante el primer bloque del barrido

Al momento de generar e implementar el barrido para N=64 con anchos de 1 y 2, la configuracion ancho=1 y ROB=32 termino correctamente, con 
CHECK=PASS y 0 errores. Por otra parte, la siguiente configuracion, ancho=1 y ROB=64, se detuvo repentinamente dentro del simulador gem5
24.1.0.1 dando el siguiente mensaje mensaje:

    TimeBuffer<T>::valid(int)
    Assertion `idx >= -past && idx <= future' failed.

AL investigar el error senala directamente a la función IEW::instToCommit. A su vez, el barrido que se estaba ejecutando se detuvo y esta corrida
no se puede considerar como completada.

### Diagnostico y ajuste propuesto y aplicado

Es importante mencionar que el fallo es compatible con un desbordamiento del bufer temporal el cual es utilizado para enviar resultados de IEW 
al commit. Utilizando un wbWidth=1, los resultados pendientes pueden necesitar de posiciones futuras que las mismas superen la capacidad 
predeterminada del bufer.

Asimismo, para poder comprobar este diagnostico, se establecio:

    --param "system.cpu[0].forwardComSize=256"

A su vez, este valor de  256 es una decision de la configuracion puntual utilizada por el equipo y no un requisito del enunciado del
proyecto (html). De la misma forma, su funcionamiento se verifico para las 24 configuraciones del barrido.

De forma similar, este parametro se mantuvo fijo en las 24 corridas oficiales. Los diversos anchos del pipeline tomaron los valores de 1, 2, 4 y 8,
el ROB tomo los valores de 32, 64 y 192 entradas y la IQ permanecio en 64 entradas.

### Conservación de evidencias y repetición

Los resultados del intento anterior se conservaron en la ruta .local/, separados del conjunto final.

Asimismo, se repitio la configuracion que habia terminado correctamente, para que todas las corridas oficiales utilizaran la misma configuracion
del bufer temporal.

Finalmente, las 24 corridas oficiales terminaron correctamente con este ajuste. Esta comprobacion corresponde a las configuraciones y al programa
utilizados en este experimento.
