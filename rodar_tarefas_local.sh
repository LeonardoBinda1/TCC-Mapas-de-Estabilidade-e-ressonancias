#!/usr/bin/env bash
# Roda um caderno como script, dividindo a grade em N tarefas paralelas nesta maquina.
#
# Uso:   scripts/rodar_tarefas_local.sh <caderno.ipynb> <N_TAREFAS> [pasta_de_saida]
# Exemplo (4 jobs, ressonancia 11:5 com o passo do pericentro):
#   PROX_PASSO=pericentro PROX_MODO=rodada_tcc \
#   scripts/rodar_tarefas_local.sh notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb 4 resultados_proxima
#
# Cada tarefa k calcula um ponto a cada N, comecando no k-esimo, e grava num CSV proprio
# (sufixo _tarefaK). Ao final, junte-os com scripts/juntar_csv.py (veja docs/REPRODUCAO.md).
# Qualquer parametro pode ser passado por variavel de ambiente com prefixo PROX_.
set -euo pipefail

if [ $# -lt 2 ]; then
  sed -n '2,12p' "$0"; exit 1
fi
CADERNO="$1"; N="$2"; PASTA="${3:-resultados_proxima}"
NUCLEOS=$(nproc 2>/dev/null || echo 1)
POR_TAREFA=$(( NUCLEOS / N )); [ "$POR_TAREFA" -lt 1 ] && POR_TAREFA=1

TMP=$(mktemp -d)
jupyter nbconvert --to script "$CADERNO" --output-dir "$TMP" --output rodar >/dev/null 2>&1
export MPLBACKEND=Agg PROX_PASTA="$PASTA" PROX_N_TAREFAS="$N"
export PROX_N_PROCESSOS="${PROX_N_PROCESSOS:-$POR_TAREFA}"

pids=()
for k in $(seq 0 $((N - 1))); do
  PROX_TAREFA="$k" python "$TMP/rodar.py" > "$TMP/log_tarefa$k.txt" 2>&1 &
  pids+=($!)
done
status=0
for p in "${pids[@]}"; do wait "$p" || status=1; done
mkdir -p "$PASTA/logs"; cp "$TMP"/log_tarefa*.txt "$PASTA/logs/"
echo "Concluido (status $status). CSV parciais e logs em $PASTA"
exit $status
