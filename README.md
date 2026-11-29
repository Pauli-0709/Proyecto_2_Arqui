# Arquitecturas paralelas para la multiplicación de matrices en gem5
Instituto Tecnológico de Costa Rica (TEC) · Arquitectura de Computadoras · Proyecto grupal #2

Este repositorio contiene los diversos programas, configuraciones, scripts y evidencias las cuales son necesarias para estudiar el rendimiento de la 
multiplicación de matrices (GEMM, C = A × B) utilizando la herramienta de  simulacion gem5, en modo System-Call Emulation (SE) sobre la 
arquitectura AArch64 implementada con ARMv8.

Asimismo, el presente trabajo analiza el paralelismo a nivel de instrucciones, el ancho superescalar y el búfer de reordenamiento (ROB), 
wla vectorización Arm SVE, la ejecución multinúcleo y la coherencia de memoria. El objetivo final es recomendar una arquitectura respaldada 
por las diversas mediciones de GEMM y teniendo en cuenta una restricción de costo.

# Tabla de contenido
1. Integrantes
2. Objetivos y experimentos
3. Distribución del trabajo
4. Tecnologías y requisitos
5. Estructura del repositorio
6. Instalación paso a paso
7. Compilación y validación
8. Ejecución de los experimentos
9. Resultados y reproducibilidad
10. Trabajo colaborativo y documentación
11. Estado y entregables


### 1) Integrantes
El presente proyecto es desarrollado por los siguientes estudiantes:
- Paulina Camacho
- Sary Vargas
- Tomás Campos
- Steven Loaiza


### 2) Objetivos y experimentos
Se utilizan programas disenados utilizando el lenguage de programacion C, matrices float de tamaño N × N y compilación estática AArch64. 
De la misma manera, los tamaños oficiales principales son de N = 64 y de N = 128. Por otra parte, las mediciones se realizan sobre la región de 
interés (ROI), marcada mediante el uso de las instrucciones m5_reset_stats() y m5_dump_stats().


| Experimento | Qué se estudia | Variantes y métricas principales | Liderazgo |
| --- | --- | --- | --- |
| **E1: línea base** | Procesadores TimingSimple, Minor y O3 | 1 núcleo; ciclos, IPC, CPI y fallos de caché L1D/L2 | Paulina Camacho y Steven Loaiza |
| **E2: superescalar** | Paralelismo a nivel de instrucciones | Anchos 1, 2, 4 y 8; ROB 32, 64 y 192; IPC, ocupación IQ/ROB y predicción | Paulina Camacho |
| **E3: vectorial** | Extensiones SVE | Escalar frente a SVE; VL de 128, 256, 384, 512, 640, 768, 896 y 1024 bits, ciclos, instrucciones y *speedup* | Steven Loaiza |
| **E4: multinúcleo** | Memoria compartida y escalabilidad | 1, 2, 4 y 8 núcleos O3; *speedup*, eficiencia y fallos L2 | Sary Vargas |
| **E5: coherencia** | MESI, MOESI y falso compartido | `MESI_Two_Level` y `MOESI_CMP_directory`; invalidaciones, mensajes y latencias | Tomas Campos |
| **E6: integración** | Selección de arquitectura | Al menos 6 configuraciones con costo ≤ 32 y GEMM con `N = 128` | Sary Vargas y Tomas Campos |


#### Modelo de costo del enunciado:
Costo = # de núcleos × (ancho_de_emisión / 2 + VL(longitud_vectorial)_en_bits / 128)
Costo máximo = 32 unidades

De la misma manera, la elección final debe considerar resultados medidos, costo y rendimiento/costo; no basta con solamente  seleccionar la 
configuración de más recursos.


### 3) Distribución del trabajo
Esta sección describe qué aporta cada rol/encargado al repositorio, no es solamente una lista de instrucciones para ejecutar manualmente. De la misma
es importante indicar que las guías detalladas permanecen en docs/ y en los documentos de apoyo del grupo.


| Rol | Responsabilidad técnica | Archivos y evidencias principales |
| --- | --- | --- |
| **Paulina Camacho** | Organizar el Git o GitHub, tambien el preparar el simulador gem5 ARM, poder establecer el entorno comun y liderar el experimento **E2**. Asimsimo, debe participar en los experimentos E1 y E6. | [Entorno Docker](docker/), [pruebas de ARM](results/environment/), [resultados de E2](results/e2/), [analisis tecnico](docs/experimento_superescalar.md) y [aporte al informe](report/e2.md). |
| **Steven Loaiza** | Desarrollar/validar los benchmarks, automatizar simulaciones y liderar **E3 (SVE)**. Facilitar programas a C y D; participar en E1 y E6. | [Resultados E1](results/e1/), [resultados E3](results/e3/) y [validaciones](results/validation/). |
| **Sary Vargas** | Liderar **E4**, evaluar 1, 2, 4 y 8 nucleos, calcular la eficiencia y estimar la fracción serial con Amdahl. Coordinar el avance de resultados de E6. | [Script de reproducción](scripts/reproducir_e4.sh), [resultados oficiales](results/e4/), [comparación i-k-j](results/e4_comparacion/) y [aporte al informe](report/e4.md). |
| **Tomas Campos** | Liderar **E5**, comparar protocolos de coherencia y cuantificar el falso compartido, con y sin relleno. | [Resultados E5](results/e5/), [script de reproduccion](scripts/reproducir_e5.sh) e [informe E5](report/e5.md). |

Paulina Camacho y Steven Loaiza realizaron el experimento E1 en conjunto. Ademas, Sary Vargas y Tomas Campos estan a cargo del experimento E6.

Finalmente, la revision de distintos resultados, el informe IEEE y la presentacion en video son tareas del equipo, cada integrante debe completar sus actividades 
correspondientes a AC1 a AC4 y la coevaluacion.

### 4) Tecnologías y requisitos
- Ubuntu nativo o en WSL2 (entorno de trabajo propuesto).
- gem5
- GCC, SCons, Python 3, Bash, Git y GitHub.
- El compilador cruzado aarch64-linux-gnu-gcc y la biblioteca libm5.a de gem5.
- matplotlib para poder producir las diversas gráficas, qemu-user es opcional ya que es util para validar los diversos binarios ARM sin medir rendimiento.
- Espacio de disco y memoria suficientes para compilar gem5, asimismo la capacidad requerida depende del equipo y del nivel de paralelismo de la compilación respectiva.

#### Entorno compartido del Docker
El entorno está disponible como una imagen Docker ya compilada. Asimismo, para usarlo, cada integrante necesita tener el Docker funcionando y la 
herramienta de Git, de la misma manera no necesita instalar gem5, SCons ni el compilador AArch64 por separado en Ubuntu.

| Elemento | Configuración |
| --- | --- |
| Imagen publicada | `ghcr.io/pauli-0709/proyecto2-gem5:24.1.0.1-env2` |
| Plataforma de la imagen | `linux/amd64` |
| Sistema base | Ubuntu 22.04 |
| Versión gem5 | 24.1.0.1 |
| Commit gem5 | `c9625ce9cc5b5a90a38327de5ac0e1870974af5e` |
| Protocolos compilados | `MESI_Two_Level` y `MOESI_CMP_directory` |
| Compilador incluido | `aarch64-linux-gnu-gcc` |

De la misma manera, es importante indicar que la imagen corre en un equipo x86-64 y gem5 simula ARM. Por ende se requiere espacio para las capas 
descomprimidas y los resultados. Asimismo además de memoria RAM suficiente para las diversas simulaciones. A su vez, la descarga evita repetir 
la compilación del simulador en forma independiente.

### 5) Estructura del repositorio

```text
Proyecto_2_Arqui/
├── README.md
├── docker/       # Entorno y compilación de gem5
├── docs/         # Plan del equipo y documentacion
├── src/          # Programas de los distintos experimentos
├── configs/      # Configuraciones de las diversas simulaciones
├── scripts/      # Validacion, ejecucion y analisis
├── tests/        # Programas de prueba del entorno
├── results/      # Evidencias, estadisticas, CSV y graficos del proyecto
└── report/       # Informe tecnico y materiales de exposicion
```

Por otra parte, la carpeta [configs/](configs/README.md) documenta las distintas configuraciones de E1, E2 y E3. Asimismos, los scripts de ejecucion
individual y barrido estan en la ruta `scripts/`. A su vez, la carpeta [report/](report/README.md) incluye los aportes de [E1](report/e1.md),
[E2](report/e2.md), [E3](report/e3.md), [E4](report/e4.md), [E5](report/e5.md) y [E6](report/e6.md) para el informe grupal.
Archivos del entorno Docker y sus pruebas:

| Ruta | Función |
| --- | --- |
| `docker/Dockerfile` | Receta única: instala dependencias, luego compila MESI/MOESI y finalmente se agrega las rutas `build/` del enunciado del proyecto. |
| `docker/ARM_MESI.defconfig` | Configuración ARM con MESI. |
| `docker/ARM_MOESI.defconfig` | Configuración ARM con MOESI. |
| `scripts/arm_env.sh` | Abre el contenedor y luego se conecta el repositorio local con `/work`. |
| `tests/environment/hola.c` | Programa de prueba que lo que realiza es una impresion de `HOLA_ARM_OK`. |
| `bin/` | Ejecutables locales generados los cuales no estan destinados a Git. |
| `results/environment/` | Configuraciones y estadísticas de las pruebas. |

### 6) Instalacion paso a paso

#### 6.1. Preparar Ubuntu

Es importante mencionar que los comandos de esta sección se ejecutan en la terminal de Ubuntu, fuera del contenedor.

En primer lugar, se debe comprobar que el Docker esté correctamente instalado y que el mismo siga funcionando:

```bash
sudo docker version
sudo docker run --rm hello-world
```

Continuamente si el Docker no está instalado, seguir la guía oficial:
https://docs.docker.com/engine/install/ubuntu/

Es importante mencionar que si se utiliza Ubuntu en WSL2 con Docker Desktop, habilitar la integración con esa distribución.

En segundo lugar, instalar Git si hace falta:

```bash
sudo apt update
sudo apt install -y git python3 python3-matplotlib
```

El Python 3 y el Matplotlib se instalan en Ubuntu porque el script del experimento E4 genera graficos fuera del Docker.
A su vez, el script general tambien comprueba ese requisito.

#### 6.2. Clonar el repositorio

En primer lugar, si todavía no se tiene el proyecto:

```bash
cd ~
git clone https://github.com/Pauli-0709/Proyecto_2_Arqui.git
cd Proyecto_2_Arqui
```

Importante si el repositorio ya está clonado, entrar en su carpeta existente.

Finalmente, lsos siguientes pasos se realizan desde la raíz del repositorio, donde esta alogado el archivo README.md y las carpetas docker, 
scripts y tests.

#### 6.3. Descargar la imagen

En primer lugar, la imagen contiene gem5 ya compilado para ARM con los protocolos del proyecto los cuales son el  MESI y el MOESI. Asimismo para 
descargarla, ejecutar el siguiente comando:

```bash
sudo docker pull --platform linux/amd64 \
  ghcr.io/pauli-0709/proyecto2-gem5:24.1.0.1-env2
```

Esperar a que termine la descarga y vuelva a aparecer el indicador de la terminal.

#### 6.4. Entrar al contenedor

```bash
bash scripts/arm_env.sh
```

Esta linea de comando tiene un script que abre una terminal dentro del contenedor utilizando la imagen env2. De la misma manera, el repositorio de Ubuntu se 
conecta con la carpeta `/work`.

Por ejemplo, un archivo guardado dentro del contenedor en `/work/results/` también aparece en la carpeta `results/` del repositorio de Ubuntu.

IMPORTANTE: A partir de este punto, los comandos de la sección 7 se ejecutan dentro del contenedor. NO ES necesario volver a compilar gem5.

### 7) Compilacion y validacion

#### 7.1. Comprobar los simuladores

En primer lugar, dentro del contenedor, entrar en la carpeta de gem5:

```bash
cd /opt/gem5
```

En segundo lugar, comprobar los dos ejecutables:

```bash
build/ARM_MESI/gem5.opt --build-info
build/ARM_MOESI/gem5.opt --build-info
```

Ambos deben mostrar gem5 24.1.0.1. El primero debe indicar el protocolo MESI_Two_Level y el segundo MOESI_CMP_directory.

#### 7.2. Compilar el programa de prueba

Es importante mencionar que el ejemplo del profesor requiere un archivo hola.c y lo compila para ARM. En este repositorio se utiliza 
`tests/environment/hola.c`, el cual tiene como objetivo imprimir el mensaje `HOLA_ARM_OK`.

En primer lugar, compilarlo dentro del contenedor:

```bash
mkdir -p /work/bin

aarch64-linux-gnu-gcc -O2 -static \
  /work/tests/environment/hola.c \
  -o /work/bin/hola_arm
```

En segundo lugar, comprobar el archivo generado:

```bash
file /work/bin/hola_arm
```

Finalmente se debe identificarse como un ejecutable AArch64 con enlace estático. Este programa se ejecutará mediante gem5.

#### 7.3. Ejecutar la simulación

En primer lugar, crear una carpeta de resultados para la prueba:

```bash
cd /opt/gem5

salida="/work/results/environment/hola_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$salida"
```

En segundo lugar, ejecutar:

```bash
build/ARM_MESI/gem5.opt -d "$salida" \
  configs/deprecated/example/se.py \
  --cpu-type=ArmTimingSimpleCPU \
  --caches --l2cache --mem-size=512MiB \
  -c /work/bin/hola_arm
```

Explicacion tecnica del anterior comandoo:

- `build/ARM_MESI/gem5.opt` inicia el simulador.
- `-d "$salida"` selecciona la carpeta de resultados.
- `se.py` configura la simulación en modo SE.
- `-c /work/bin/hola_arm` selecciona el programa compilado.

Es importante mencionar que la opción `-d` debe colocarse antes de `se.py`. A su vez, se guardaran los resultados en `/work` porque es la 
carpeta del repositorio y la misma permite conservarlos al cerrar el contenedor.

#### 7.4. Comprobar el resultado

Inmediatamente después de la simulación, ejecutar:

```bash
echo "Código de salida: $?"
test -s "$salida/stats.txt" && echo "Estadísticas generadas"
```

La prueba debe imprimir `HOLA_ARM_OK`, terminar normalmente, y poder mostrar el código de salida `0` y generar un archivo `stats.txt` no vacío.

Para consultar las CPU disponibles:

```bash
build/ARM_MESI/gem5.opt \
  -d /work/results/environment/lista_cpu \
  configs/deprecated/example/se.py --list-cpu-types
```

#### 7.5. Salir del contenedor

```bash
exit
```

Este comando te devuelve al entorno de Ubuntu y continuamente se pueden consultar los resultados:

```bash
ls results/environment
```

La imagen y los resultados permanecen guardados. Para volver a entrar en otro momento, ejecutar `bash scripts/arm_env.sh` desde el repositorio.

### 8) Ejecucion de los experimentos

#### E1: linea base de un nucleo

El experimento E1 tiene como objetivo el comparar el mismo GEMM escalar teniendo en cuenta las siguientes configuraciones: el TimingSimple, el
Minor y el O3 con un nucleo y teniendo matrices de tamano de N=64 y de tamano de N=128.

Asimismo, desde la raiz del repositorio en Ubuntu, con la imagen del Docker de la seccion 6 ya instalada y probada, se puede reproducir este experimento
por completo con un solo comando:

```bash
bash scripts/arm_env.sh bash scripts/reproducir_e1.sh
```

De la misma manera, es importante mencionar que el comando ejecuta y valida las 6 corridas diferentes, ademas extrae el archivo CSV del primer bloque
de la region de interes y a su vez genera el grafico de la IPC y los distintos ciclos. Finalmente, el mensaje en pantalla de `REPRODUCCION_E1_OK` indica que
termino correctamente la ejecucion del experimento y tambien muestra la carpeta `.local/e1.XXXXXX`, donde se almacenan los archivos generados en la prueba.

Por otra parte, se pueden consultar las [corridas oficiales](results/e1/corridas/), el archivo [CSV de metricas](results/e1/resumen_linea_base.csv), el [grafico de IPC y ciclos](results/e1/grafico_linea_base.png)
y el [analisis de E1](report/e1.md).


#### E2: arquitectura superescalar

El barrido utiliza la funcion GEMM escalar con un nucleo ARM O3 y tiene en cuenta las siguientes caracteristicas:

| Parametro | Valores |
| --- | --- |
| Tamano de matriz N | 64 y 128 |
| Ancho del pipeline | 1, 2, 4 y 8 |
| Entradas del ROB | 32, 64 y 192 |

Asimismo, son 12 configuraciones distintas por tamano y 24 corridas en total.

Los siguientes comandos se ejecutan desde la raiz del repositorio en Ubuntu, fuera del docker.
NOTA: se requiere del Docker funcionando y la imagen env2 descargada segun lo especificado en la seccion 6.

**Ejecutar o verificar el barrido completo:**

```bash
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 64 &&
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 128
```

Cada uno de los comandos recorre los 4 anchos y los 3 tamaños del ROB. A su vez, las corridas se ejecutan secuencialmente.

Al terminar correctamente cada una de ellas, cada uno de los tamano debe generar una impresion en pantalla del siguiente mensaje:

```text
BLOQUE_COMPLETO N=64 CORRIDAS=12
BLOQUE_COMPLETO N=128 CORRIDAS=12
```

**Ejecutar por bloques de 6 configuraciones:**

```bash
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 64 1 2
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 64 4 8
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 128 1 2
bash scripts/arm_env.sh bash scripts/barrido_superescalar.sh 128 4 8
```

En este punto se debe esperar a que termine cada bloque y comprobar su mensaje respectivo "BLOQUE_COMPLETO" antes de continuar con el siguiente bloque.

**Comportamiento ante resultados existentes:**

- Si la carpeta de una corrida no existe, el script va a compilar el programa, continuamente ejecuta el simulador gem5 y verifica las evidencias generadas.
- Si ya existe, comprueba las evidencias y su correspondencia con el codigo y la configuracion actuales, no vuelve a ejecutar esa simulación.
- Si el script encuentra una corrida incompleta o incompatible, se detiene.
- Finalmente, los resultados publicados ya vienen incluidos al clonar el repositorio. Por esta razon, al ejecutar estos comandos sobre un clon 
  completo del repositorio verifica las corridas existentes.

De la misma manera, es importante mencionar que los resultados se guardan en la siguiente ruta:

- results/e2/n64/anchoW_robR/
- results/e2/n128/anchoW_robR/

Simbologia:
W representa el ancho y R las entradas del ROB.

Por otra parte, las instrucciones para repetir las distintas simulaciones, poder conservar las simulaciones previas y revisar las evidencias 
estan en:
[documentación de E2](docs/experimento_superescalar.md).

**Reproducir los CSV y los graficos de E2**

Desde la raiz del repositorio en Ubuntu, ejecutar los siguientes comandos:

```bash
# Verificar las 24 corridas y regenerar las tablas y los graficos de E2.
bash scripts/arm_env.sh bash scripts/reproducir_e2.sh
```

Es imporntante mencionar que el script verifica las 24 corridas y regenera el archivo `e2_metricas.csv` a partir de las estadisticas de la region
de interes. Asimismo, para poder calcular `e2_ocupacion.csv`, se reutiliza las diversas muestras publicadas en la ruta `results/e2/ocupacion/`.
Estos archivos CSV quedan en la ruta `results/e2/summary/`. De la misma manera, los graficos `e2_ipc.png` y `e2_ocupacion.png` quedan en la ruta
`results/e2/figures/`. Finalmente, el mensaje en pantalla de `REPRODUCCION_E2_OK` confirma que el proceso termino correctamente.

**Regenerar el experimento E2 desde cero (opcional)**

Desde la raiz del repositorio en Ubuntu, ejecutar:

```bash
bash scripts/arm_env.sh bash scripts/regenerar_e2_desde_cero.sh
```

Este script en especifico vuelve a ejecutar las 24 configuraciones en el simulador gem5 y toma nuevas muestras de ocupacion de la IQ y del ROB. 
Asimismo, las distintas simulaciones y las muestras se generan desde cero, sin reutilizar las pruebas ya antes publicadas en el repositorio. 
A su vez, los 2 archivos CSV y los 2 graficos quedan en la ruta `.local/e2_desde_cero.XXXXXX/results/e2/`. Finalmente, el mensaje en pantalla de
`E2_DESDE_CERO_OK` muestra que se realizo correcto y la ruta de la ejecucion.

#### E3: extensiones vectoriales SVE

Responsable: Steven Loaiza

Estado: Completado

En primer lugar, se logro validar y publicar las 32 corridas del barrido correspondiente, 16 para un tamano de N=64 y 16 para un tamano de N=128. Asimsimo, los 
resultados incluyen los CSV de la region de interes, las 16 comparaciones escalar/SVE y el grafico de speedup correspondiente.

De la misma manera, el barrido y la generacion de los CSV y las figuras se pueden ejecutar con un solo comando (solicitud del enunciado html). A su vez, es importante
mencionar que el analisis incluye la comparacion de contadores entre un VL=512 y un VL=640 para un tamano de N=128.

La validacion utiliza:

- Programa: src/gemm_sve.c.
- Script: scripts/test_gemm_sve.sh.
- CPU: un nucleo ArmO3CPU, con caches L1 y L2.
- Tamanos de matriz: N=16 y N=17.
- Longitudes vectoriales: 128, 256, 384, 512, 640, 768, 896 y 1024 bits.
- Un mismo ejecutable estatico AArch64 para las 16 pruebas.

De la misma manera, para el tamano de N=17 permitio comprobar el manejo de bloques incompletos de columnas. A su vez, cada resultado se compara contra 
una referencia calculada utilizando variables de tipo double y esta fuera de la region de interes.

**Repetir la validacion funcional**

Desde la raiz del repositorio en Ubuntu, entrar al Docker:

```bash
bash scripts/arm_env.sh
```

Dentro del Docker:

```bash
cd /work
bash scripts/test_gemm_sve.sh results/validation/gemm_sve_suite_o3_repeticion1
```

La carpeta de salida debe ser nueva. Si esta ya existe, utilizar otro nombre para conservar las evidencias anteriores.

Al completar correctamente las pruebas, el script debe mostrar:

```text
VALIDACION_SVE_COMPLETA CORRIDAS=16
```

Las evidencias originales estan publicadas en la ruta del repositorio results/validation/gemm_sve_suite_o3/. Ademas, se incluye el codigo y el script
utilizados, los datos de compilacion, el desensamblado del mismo y para cada una de las corridas la configuracion, el registro, las estadisticas y los
resultados de validacion correspondientes.

Por otra parte, la explicacion del ajuste de CPU y los resultados se encuentran en
[Validacion funcional de GEMM SVE](docs/validacion_gemm_sve.md).

**Barrido de rendimiento completado**

Responsable: Steven Loaiza

| Tamano | Corridas escalares | Corridas SVE | Total |
| --- | --- | --- | --- |
| N=64 | 8 | 8 | 16 |
| N=128 | 8 | 8 | 16 |

En primer lugar, las evidencias se encuentran en las siguientes rutas: `results/e3/n64/` y `results/e3/n128/`. Por otra parte, cada carpeta contiene un 
`validation.txt` el cual confirma las 16 corridas.

De la misma manera, la ejecucion utiliza:

- `configs/configuracion_vectorial.sh`: hardware comun.
- `scripts/ejecutar_vectorial.sh`: compilacion, ejecucion y validacion.
- `scripts/barrido_vectorial.sh`: barrido de las ocho longitudes vectoriales.

Ambas versiones se compilan estaticamente para AArch64 con optimizacion -O2. Asimismo, la autovectorizacion esta desactivada para conservar el calculo
escalar en la referencia. De la misma manera, el programa SVE utiliza intrinsecos vectoriales. Finalmente, el desensamblado se conserva como evidencia 
del codigo ejecutado.

Las pruebas de tamano N=16 y N=17 corresponden a la validacion funcional. Por otra parte, las corridas con un tamano de N=64 y N=128 corresponden al estudio 
de rendimiento.

**Procesamiento de resultados**

El procesamiento utiliza los siguientes scripts:

- `scripts/parse_stats.py`: extraccion del primer bloque de la ROI.
- `scripts/resumir_e3.py`: organizacion de las corridas y calculo del speedup.

Asimismo, los archivos generados son los siguientes:

| Archivo | Contenido |
| --- | --- |
| `results/e3/summary/e3_metricas.csv` | 32 corridas con N, VL, programa y metricas de la ROI |
| `results/e3/summary/e3_speedup.csv` | 16 comparaciones escalar/SVE con instrucciones, ciclos, tiempos y speedup |

A su vez, para regenerar ambos CSV desde la raiz del repositorio en la consola de Linux:

```bash
python3 scripts/resumir_e3.py # Procesar las estadisticas existentes y regenerar los CSV.
```

El comando no repite las simulaciones. Solamente reutiliza los resultados obtenidos y reemplaza los CSV derivados de la carpeta summary.

El mensaje esperado es el siguiente:

```text
RESUMEN_E3_OK CORRIDAS=32 PAREJAS=16
```

Por otra parte, el speedup se calcula como el tiempo simulado escalar dividido entre el tiempo simulado SVE para el mismo N y VL. Ademas, tambien se calcula la
razon de ciclos como comprobacion de consistencia.

Los detalles del extractor estan en
[Extraccion de estadisticas de la ROI](docs/extraccion_roi.md).

### Grafico de speedup de E3

El script que esta en la ruta `scripts/graficar_e3.py` utiliza `results/e3/summary/e3_speedup.csv` esto con el fin de generar el grafico de speedup
frente a VL para los tamanos de N=64 y de N=128.

Asimismo, las figuras se guardan en la ruta `results/e3/figures/`, en formatos PNG y SVG. A su vez, el speedup se calcula como tiempo escalar dividido 
entre tiempo SVE.

![Speedup de E3 frente a VL](results/e3/figures/e3_speedup_vs_vl.png)

Por otra parte, el analisis explica las mesetas que se logran visualizar en el grafico para un tamano de N=64 a partir del numero de grupos de columnas. A su vez, 
para un tamano de N=128, se cuantifica la caida de rendimiento al pasar de un VL=512 a un VL=640.

[Analisis y conclusiones del experimento E3](docs/experimento_vectorial.md#conclusiones-del-experimento-e3)

El analisis realizado incorpora una evidencia de mayor presion sobre la memoria para el caso con un tamano de N=128 y con un VL=640. Asimismo, la causa inicial 
exacta no se considera demostrada.

**Reproducir la comparacion de memoria**

Desde la raiz del repositorio, en Ubuntu:

```bash
# Comparar 8 metricas de la ROI para un tamano de N=128 con un VL=512 y un VL=640.
python3 scripts/comparar_memoria_e3.py
```

El resultado generado se guardara en la siguiente ruta:
`results/e3/summary/e3_memoria_n128_vl512_vs_vl640.csv`.

A su vez, se utilizan estadisticas existentes, las cuales no necesitan el volver a repetir las distintas simulaciones. El comando reemplaza solamente ese CSV derivado.

### Reproducir E3 con un solo comando

Desde la raiz del repositorio, ejecuta este comando para correr el experimento E3 desde su punto inicial:

```bash
bash scripts/arm_env.sh bash scripts/ejecutar_e3_completo.sh
```

En primer lugar, es importan mencioanr que el script ejecuta las 16 corridas correspondientes para un tamano de N=64 y 16 para un tamano de N=128. A su vez, al comenzar,
se crea una carpeta `results/e3_repeticion.XXXXXX` e imprime su debida ruta. Asimismo, las corridas se guardan en las carpetas `n64/` y `n128/` y los 3 CSV quedan en la
carpeta `summary/` y el grafico en formato PNG y SVG queda en la carpeta `figures/`.

Por otra parte, tambien es clave indicar que si ya se tienen realizadas las corridas oficiales del experimento y se quiere volver a generar sus CSV y figuras, ejecutar el
siguiente comando:

```bash
bash scripts/arm_env.sh bash scripts/reproducir_e3.sh
```

En segundo lugar, para procesar otro barrido guardado, se debe pasar su carpeta como un argumento. A su vez, esa carpeta debe contener `n64/` y `n128/`, y estar dentro del 
repositorio para que el Docker pueda leerla.

Finalmente, el mensaje `REPRODUCCION_E3_OK CSV=3 FIGURAS=2` confirma que termino el procesamiento de forma correcta y exitosamente.

[Conclusiones del experimento E3](docs/experimento_vectorial.md#conclusiones-del-experimento-e3)

#### Pruebas funcionales de los experimentos: E4 y E5

- [GEMM paralelo por filas](docs/gemm_paralelo.md). 4 corridas en el simulador gem5 con un tamano de N=16 y 1, 2, 4 y 8 hilos. [Evidencia publicada](results/validation/gemm_paralelo_n16.BJhgEJ/).
- [Falso compartido](docs/falso_compartido.md). 4 corridas en el simulador gem5 con 2 nucleos, con y sin relleno de 64 bytes, usando MESI y MOESI. [Evidencia publicada](results/validation/falso_compartido_n2.0e1qLs/).


#### E4. Multiprocesador con el GEMM paralelo por filas

El experimento E4 mide matrices de tamaños de N = 64 y de N = 128 con 1, 2, 4 y 8 nucleos en ArmO3CPU de ancho 2 y un hilo por nucleo. Asimismo, el barrido
oficial usa el archivo de la ruta: `src/gemm_paralelo.c`. Es importante mencionar que la variante que se encuentra en la ruta: `src/gemm_paralelo_ikj.c` se ejecuto con las
mismas configuraciones para comparar el efecto del orden de los bucles.

Por otra parte, desde la raíz del repositorio en Ubuntu, con el Docker, la imagen ARM de la sección 6, el Python 3 y la herramienta de Matplotlib instalados, ejecutar el siguiente
comando:

```bash
bash scripts/reproducir_e4.sh
```

Este script invoca el contenedor para las simulaciones correspondientes. Asimismo, este script por defecto va a reutilizar las corridas validas disponibles y regenera los
resumenes y los diversos graficos del experimento. Finalmente, el mensaje en pantalla de `E4 COMPLETO` confirma la comprobacion final del experimento E4.

- [CSV del barrido oficial](results/e4/summary/e4_metricas.csv)
- [Gráfico de speedup medido, ideal y ajustado con Amdahl](results/e4/summary/e4_speedup.png)
- [Comparación con i-k-j](results/e4_comparacion/e4_comparacion.md)
- [Informe de E4](report/e4.md)

#### E5. Coherencia de memoria y falso compartido

Este experimento en particular compara el MESI_Two_Level y el MOESI_CMP_directory con el Ruby y de 2 a 8 nucleos. Asimismo, el barrido ejecuta las 28 corridas de falso
compartido con y sin relleno y las 28 corridas del GEMM paralelo con un tamano de N = 64 y con un tamano N = 128.

De la misma manera, desde la raiz del repositorio en Ubuntu, con la imagen Docker del proyecto instalada, se debe ejecutar el siguiente comando:

```bash
bash scripts/arm_env.sh bash scripts/reproducir_e5.sh
```

Por otra parte, cada ejecucion genera las corridas en una carpeta nueva `.local/e5.*`. A su vez, la ruta final aparece como `SALIDA_E5`. Resultados publicados: [56 corridas](results/e5/), [CSV de coherencia](results/e5/summary/e5_coherencia.csv) y [graficos](results/e5/figures/).
De la misma forma, la carpeta `summary/` contiene los 3 archivos CSV y el resumen, y `figures/` contiene los 4 graficos correspondientes al experimento.

- [Explicacion de la coherencia y el falso compartido](report/e5.md)

#### E6. Integracion y propuesta bajo presupuesto

Desde la raiz del repositorio en Ubuntu, ejecutarel siguiente comando:

```bash
bash scripts/arm_env.sh bash scripts/reproducir_e6.sh
```

Este script en especifico reutiliza las corridas validadas y el mismo ejecuta las que falten. A su vez, genera los archivos CSV y los graficos para N=128 y N=256, y el
analisis con presupuesto de 16 unidades. Al finalizar muestra en pantalla el mensaje de `REPRODUCCION_E6_OK`.

Los resultados se pueden consultar en [results/e6/](results/e6/) y el analisis en [report/e6.md](report/e6.md).

### 9) Resultados y reproducibilidad

#### Reproduccion opcional de E1 a E6 con un solo comando

Desde la raiz del repositorio en Ubuntu, con el Docker, la imagen del proyecto instalada y el Python 3 con Matplotlib instalados,
se puede ejecuta el siguiente comando para reproducir los 6 experimentos con un solo comando:

```bash
bash scripts/reproducir_todo.sh
```

Asimismo este script en particular ejecuta los 6 experimentos en orden. En el modo normal, vuelve a simular los experimento E1 y E5
y aprovecha las corridas guardadas de los experimentos E2, E3, E4 y E6 para regenerar sus archivos CSV y sus graficos.

Por otra parte, para repetir las simulaciones de los 6 experimentos desde el inicio sin reutilizar ninguna corrida, se debe ejecutar
el siguiente comando:

```bash
bash scripts/reproducir_todo.sh --desde-cero
```

Tambien se puede agregar la configuracion `--n1024` para poder incluir N=1024 en el analisis de sensibilidad del experimento E6. 
Nota: esa simulacion en especifico puede tardar mucho tiempo.

Por otra parte, cada ejecucion guarda sus archivos en una carpeta nueva bajo la ruta `.local/reproduccion.*`. Ademas, se puede consultar
`resumen.tsv` para ver el estado y la duracion de ejecucion de cada experimento, y los archivos `E1.log` a `E6.log` para revisar el detalle.
Finalmente, si los 6 terminan correctamente, el script muestra en pantalla el mensaje `REPRODUCCION_GENERAL_OK EXPERIMENTOS=6`.

------------------------------------------------------------------------------------------------------------------
En primer lugar, el barrido E2 conserva una carpeta por configuracion. Asimismo, cada carpeta incluye lo siguiente:

- stats.txt: estadisticas generadas por gem5.
- config.ini y config.json: configuracion efectiva.
- command.txt: comando de simulacion utilizado.
- run.log: salida del simulador y comprobacion CHECK=PASS.
- validation.txt: confirmacion de validacion de la corrida.
- source.sha256 y binary.sha256: hashes de fuente y ejecutable.
- compiler.txt, build.log y binary_info.txt: datos de compilacion.
- gem5_build_info.txt: informacion del simulador.
- kernel_asm.txt: desensamblado del kernel escalar.
- Copias de configuracion_superescalar.sh y ejecutar_superescalar.sh.

Por otra parte, el entorno utilizado es la imagen Docker 24.1.0.1-env2 con gem5 24.1.0.1. A su vez, las 24 corridas oficiales utilizan 
forwardComSize=256.

De la misma manera, la region de interes esta delimitada por m5_reset_stats() y m5_dump_stats(). A su vez, con el programa y la configuracion 
actuales, el primer bloque de stats.txt corresponde al volcado de la ROI. Asimismo, el bloque final va a incluir el trabajo posterior y el mismo
no debe usarse como sustituto del primero.

Asimismo, los diversos scripts de barrido ejecutan las simulaciones y los mismos validan las corridas realizadas. A su vez, a partir de estos datos 
almacenados, `scripts/reproducir_e3.sh`  genera los 3 diferentes archivos tipo CSV y el gráfico de speedup correspondiente en formatos PNG y SVG.

Para el experimento E2, el [CSV de rendimiento](results/e2/summary/e2_metricas.csv) presenta el resumen de las 24 corridas ejecutada y el [CSV de ocupacion](results/e2/summary/e2_ocupacion.csv)
presenta el resumen de las muestras del IQ y del ROB. Asimismo, ambos archivos CSV y los 2 graficos ejecutados se pueden regenerar con el comando de E2
el cual esta documentado en la seccion 8.

Por otra parte, la prueba de hola mundo comprueba el entorno y no sustituye las validaciones de GEMM.

### 10) Trabajo colaborativo y documentación

Los programas y scripts se editan en el repositorio de Ubuntu. Asimismo, los cambios deben aparecer dentro del contenedor en `/work`.

De la misma manera, cada integrante debe descargar la imagen publicada y ejecutar la prueba inicial antes de trabajar en los experimentos, para
verificar el funcionamiento correcto del docker.

#### Construir la imagen desde el Dockerfile

Es importante mencionar que este paso solo se necesita para reconstruir el entorno. No es necesario para utilizar la imagen descargada.

En primer lugar, desde Ubuntu, en la raíz del repositorio, ejecutar los siguientes comandos:

```bash
sudo docker build --progress=plain --build-arg JOBS=1 \
  -f docker/Dockerfile \
  -t proyecto2-gem5:rebuild \
  docker
```

Es importante mencionar que el Dockerfile instala las herramientas, compila gem5 para MESI y MOESI y agrega las rutas build/ utilizadas en el 
enunciado.

Asimismo, JOBS indica cuántos trabajos de compilación se ejecutan simultáneamente. La construcción puede tardar varias horas si no hay caché. De la 
misma manera, la imagen reconstruida queda guardada como `proyecto2-gem5:rebuild` y a su vez el lanzador continúa utilizando env2.

En segundo lugar, para comprobar los ejecutables de la imagen reconstruida:

```bash
sudo docker run --rm proyecto2-gem5:rebuild \
  /opt/gem5/build/ARM_MESI/gem5.opt --build-info

sudo docker run --rm proyecto2-gem5:rebuild \
  /opt/gem5/build/ARM_MOESI/gem5.opt --build-info
```

Finalmente, antes de publicar una nueva versión, se debe repetir también la prueba ARM utilizando esa imagen en particular.

#### Seguimiento del equipo

En el [tablero de tareas](docs/plan_equipo.md) se registra los diversas personas responsables de las mismas, teniendo en cuenta los estados, 
fechas objetivo, dependencias y evidencias.

Asimismo, se revisa dos veces por semana. A su vez, cada tarea se cierra cuando su evidencia esta publicada en el repositorio oficial y revisada por el grupo de trabajo.

Por otra parte, los commits representan avances concretos, como lo son la organizacion, la implementacion, la validacion, los resultados o 
documentacion de los mismo. Antes de subir cambios se debe revisar la lista de los archivos incluidos en el commit.


### 11) Estado y entregables

- Imagen Docker env2 publicada.
- Ejecutables MESI y MOESI comprobados mediante --build-info.
- Listado de CPU obtenido correctamente.
- Prueba inicial ARM completada con HOLA_ARM_OK, código cero y estadísticas.
- GEMM escalar validado de forma nativa para N=16, N=64 y N=128.
- GEMM escalar validado en gem5 ARM para N=16, con CHECK=PASS.
- Validacion ARM repetida por Paulina Camacho y publicada en results/validation/.
- Configuracion ARM O3 parametrizable de E2 implementada.
- Barrido secuencial y verificacion de corridas existentes implementados.
- E2: 24 corridas publicadas y verificadas respectivamente, 12 para un tamano de  N=64 y 12 para un tamano de N=128.
- E2: se publicaron los 2 archivos CSV, los graficos correspondientes del IPC y de la ocupacion. Ademas se publico en el repositorio el analisis de resultados y el comando de reproduccion del experimento.
- GEMM SVE implementado en la ruta src/gemm_sve.c y con verificacion contra una referencia teniendo variables de tipo double y medicion delimitada por m5_reset_stats() y m5_dump_stats().
- Validacion funcional SVE completada: 16 pruebas con un CPU ArmO3CPU para un tamano de N=16 y de N=17 y 8 longitudes vectoriales y que las mismas imprimieron en pantalla con CHECK=PASS.
- Vectorizacion SVE comprobada mediante el desensamblado del kernel.
- E3: 32 corridas de rendimiento publicadas, 16 para un tamano de  N=64 y 16 para un tamano de  N=128 y hardware equivalente en cada pareja escalar/SVE.
- El [extractor de ROI](docs/extraccion_roi.md) se comprobo con las 32 corridas ejecutadas para el experimento E3. La opcion `--solo-globales` se probo con el GEMM paralelo de 4 hilos y el falso compartido con MESI sin relleno.
- E3: CSV de 32 corridas y 16 comparaciones escalar/SVE generados mediante scripts/resumir_e3.py y publicados en results/e3/summary/.
- E3: graficos, analisis y conclusiones finales completados.
- GEMM paralelo por filas implementado y validado en gem5 con un tamano de N=16 y 1, 2, 4 y 8 hilos.
- Falso compartido implementado y validado en el simulador gem5 con Ruby. Las 4 corridas con 2 nucleos y 1000 incrementos por hilo pasaron con el mensaje de CHECK=PASS y se tuvo 0 errores: MESI y MOESI, con y sin relleno de 64 bytes.
- E1: 6 corridas validadas, el archivo CSV, el grafico correspondiente, el analisis y la reproduccion del experimento con un solo comando.
- E4 completado: 8 corridas oficiales y 8 corridas de la variante `i-k-j` validadas y publicadas en el repositorio, con el archivo CSV, los graficos correspondientes, el ajuste de Amdahl y [análisis de resultados](report/e4.md).
- E5: el script permite ejecutar el barrido de las 56 corridas y poder generar los archivos CSV, los diversos graficos y el resumen correspondiente con un solo comando.
- E6: 24 corridas publicadas, correspondientes a 12 configuraciones para N=128 y N=256. La seccion 8 indica como reproducir el experimento.
