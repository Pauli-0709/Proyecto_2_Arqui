#!/usr/bin/env bash
set -euo pipefail

uso() {
    cat <<'EOF'

Uso desde Ubuntu: bash scripts/reproducir_todo.sh [--desde-cero] [--n1024]

Ejecuta los experimentos E1 al E6 con el Docker y Python 3 con Matplotlib en Ubuntu.
Los experimentos E1 y E5 siempre se simulan desde cero. Por defecto los experimentos E2, E3, E4 y E6
aprovechan las corridas publicadas para regenerar sus archivos CSV y graficos correspondientes.

  --desde-cero  Repite tambien las simulaciones de E2, E3, E4 y E6.
  --n1024       Agrega N=1024 a la sensibilidad de E6. Nota: esta opcion puede tardar mucho.

A su vez, cada ejecucion guarda sus resultados y registros en la ruta .local/reproduccion.*.
Asimismo, continua tras el fallo de un experimento y devuelve un codigo distinto de 0
si alguno falla. Consulta el archivo resumen.tsv y el registro de cada experimento.
EOF
}

# Selecciona el modo de reproduccion y los tamanos del experimento E6.
desde_cero=0
tamanos_e6='128 256'
while (( $# )); do
    case "$1" in
        --desde-cero) desde_cero=1 ;;
        --n1024) tamanos_e6='128 256 1024' ;;
        -h|--help) uso; exit 0 ;;
        *)
            printf 'Argumento desconocido: %s\n' "$1" >&2
            uso >&2
            exit 2
            ;;
    esac
    shift
done

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

# El experimento E4 abre el Docker por su cuenta y genera sus graficos correspondientes en Ubuntu.
if ! command -v docker >/dev/null; then
    printf 'ERROR: ejecuta este script desde Ubuntu con Docker instalado.\n' >&2
    exit 1
fi
if ! python3 -c 'import matplotlib'; then
    printf 'ERROR: E4 requiere Python 3 con Matplotlib en Ubuntu.\n' >&2
    exit 1
fi

# Cada ejecucion trabaja en su propia copia y guarda el commit de referencia.
mkdir -p .local
salida=$(mktemp -d "$PWD/.local/reproduccion.XXXXXX")
trabajo="$salida/trabajo"
mkdir -p "$trabajo/results"
printf 'Salida general: %s\n' "$salida"
{
    printf 'fecha=%s\n' "$(date -u +%FT%TZ)"
    printf 'commit=%s\n' "$(git rev-parse HEAD 2>/dev/null || printf 'desconocido')"
    printf 'desde_cero=%s\ntamanos_e6=%s\n' "$desde_cero" "$tamanos_e6"
} > "$salida/manifest.txt"
cp -a -- scripts configs src "$trabajo/"

script_e2=reproducir_e2.sh
script_e3=reproducir_e3.sh
marca_e2=REPRODUCCION_E2_OK
if (( desde_cero )); then
    script_e2=regenerar_e2_desde_cero.sh
    script_e3=ejecutar_e3_completo.sh
    marca_e2=E2_DESDE_CERO_OK
else
    cp -a -- results/{e2,e3,e4,e4_ikj,e6} "$trabajo/results/"
fi
cd -- "$trabajo"

resumen="$salida/resumen.tsv"
printf 'experimento\testado\tduracion_s\tregistro\n' > "$resumen"
fallos=0

# Exige que el comando termine bien y emita su mensaje de confirmacion.
ejecutar() {
    local experimento=$1 marca=$2
    local registro="$1.log" inicio=$SECONDS estado=FALLO
    shift 2

    printf '\n=== %s ===\n' "$experimento"
    if "$@" 2>&1 | tee "$salida/$registro"; then
        if grep -Eq "^${marca}([[:space:]:]|$)" "$salida/$registro"; then
            estado=OK
        else
            printf 'Falta la confirmacion %s en %s.\n' "$marca" "$registro" >&2
        fi
    fi
    if [[ $estado == FALLO ]]; then
        fallos=$((fallos + 1))
    fi
    printf '%s\t%s\t%s\t%s\n' \
        "$experimento" "$estado" "$((SECONDS - inicio))" "$registro" >> "$resumen"
    printf '%s %s\n' "$experimento" "$estado"
}

# Corre los experimentos en orden y guarda un registro por cada uno.
contenedor=(bash scripts/arm_env.sh)
ejecutar E1 REPRODUCCION_E1_OK "${contenedor[@]}" bash scripts/reproducir_e1.sh
ejecutar E2 "$marca_e2" "${contenedor[@]}" bash "scripts/$script_e2"
ejecutar E3 REPRODUCCION_E3_OK "${contenedor[@]}" bash "scripts/$script_e3"
ejecutar E4 'E4 COMPLETO' env REHACER=0 bash scripts/reproducir_e4.sh
ejecutar E5 REPRODUCCION_E5_OK "${contenedor[@]}" bash scripts/reproducir_e5.sh
ejecutar E6 REPRODUCCION_E6_OK "${contenedor[@]}" env "TAMANOS=$tamanos_e6" bash scripts/reproducir_e6.sh

printf '\nResumen: %s\n' "$resumen"
cat -- "$resumen"
if (( fallos )); then
    printf 'REPRODUCCION_GENERAL_FALLO EXPERIMENTOS=%s\n' "$fallos" >&2
    exit 1
fi
printf 'REPRODUCCION_GENERAL_OK EXPERIMENTOS=6\n'
