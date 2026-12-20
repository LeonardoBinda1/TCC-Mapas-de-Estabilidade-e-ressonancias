#!/usr/bin/env bash
# Teste de fumaca: executa os 3 cadernos com parametros minimos (poucos segundos cada).
# Serve para conferir que o ambiente e os cadernos funcionam. NAO produz resultados cientificos.
set -euo pipefail
cd "$(dirname "$0")/.."
SAIDA=$(mktemp -d)
export PROX_N_ORB=300 PROX_PASSO_GRADE=20 PROX_N_SERIE=300 PROX_PASTA="$SAIDA/res"
export PROX_TESTE_MASSAS=0 PROX_VALIDAR_REPETICAO=0 MPLBACKEND=Agg
for nb in notebooks/*.ipynb; do
  echo ">>> $nb"
  jupyter nbconvert --to notebook --execute "$nb" --output-dir "$SAIDA" \
    --ExecutePreprocessor.timeout=600 >/dev/null 2>&1
done
echo "Cadernos executados sem erro. Saidas temporarias em $SAIDA"
