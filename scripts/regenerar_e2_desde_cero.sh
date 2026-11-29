#!/usr/bin/env bash
set -euo pipefail

# Entrar a la raiz del repositorio.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."



# Crear un espacio nuevo para esta ejecucion en especifico.
mkdir -p .local
salida=$(mktemp -d .local/e2_desde_cero.XXXXXX)
printf 'Resultados de esta ejecucion: %s/results/e2\n' "$salida"


# Copiar el codigo y los scripts que se necesitan para ejecutar el experimento E2.
mkdir -p "$salida"/{scripts,configs,src}
cp -- src/gemm_scalar.c "$salida/src/"
cp -- configs/configuracion_superescalar.sh "$salida/configs/"
cp -- scripts/{barrido_superescalar.sh,ejecutar_superescalar.sh,barrido_ocupacion_e2.sh,medir_ocupacion_e2.py,parse_stats.py,resumir_e2.py,graficar_e2.py} \
    "$salida/scripts/"
cd -- "$salida"


# Comprobar que Python pueda generar los graficos correspondientes.
export MPLCONFIGDIR="$PWD/.matplotlib"
python3 -c 'import matplotlib'



# Compilar el GEMM y poder ejecutar las 12 configuraciones de cada tamano.
bash scripts/barrido_superescalar.sh 64
bash scripts/barrido_superescalar.sh 128

# Repetir cada una de las corridas corridas para medir la IQ y el ROB durante 1024 ciclos.
bash scripts/barrido_ocupacion_e2.sh


# Crear las 2 tablas que corresponden al archivo CSV y los 2 graficos con los datos de esta ejecucion.
python3 scripts/resumir_e2.py
python3 scripts/graficar_e2.py

#Mensaje final en pantalla, de verificacion y ejecucion correcta.
printf 'E2_DESDE_CERO_OK SALIDA=%s/results/e2\n' "$salida"
