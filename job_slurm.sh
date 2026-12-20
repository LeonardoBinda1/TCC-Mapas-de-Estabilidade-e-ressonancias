#!/bin/bash
# Modelo de job para cluster SLURM: um job array em que cada tarefa calcula uma fatia da grade.
#
# Edite as linhas #SBATCH (particao, tempo, conta) conforme o seu cluster, e depois:
#   sbatch scripts/job_slurm.sh
# Terminado o array, junte os CSV e gere as figuras (docs/REPRODUCAO.md, secao 4).
#
#SBATCH --job-name=proxima
#SBATCH --array=0-19              # 20 tarefas; N_TAREFAS abaixo deve ser igual a 20
#SBATCH --cpus-per-task=1
#SBATCH --time=72:00:00
#SBATCH --mem=2G
#SBATCH --output=logs/proxima_%A_%a.out
#SBATCH --error=logs/proxima_%A_%a.err
set -euo pipefail
mkdir -p logs

# ---- configuracao da rodada (qualquer parametro dos cadernos aceita PROX_<NOME>) ----
CADERNO=notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb
export PROX_PASSO=pericentro        # 'artigo' ou 'pericentro'
export PROX_MODO=artigo             # 'teste', 'rodada_tcc' ou 'artigo' (10^6 orbitas)
export PROX_N_TAREFAS=20
export PROX_TAREFA=${SLURM_ARRAY_TASK_ID}
export PROX_N_PROCESSOS=1
export PROX_PASTA=resultados_proxima
export MPLBACKEND=Agg
# -------------------------------------------------------------------------------------

# module load python/3.11            # se o cluster usar modulos
# source venv/bin/activate           # ou o ambiente virtual com requirements.txt

TMP=${TMPDIR:-/tmp}/proxima_${SLURM_ARRAY_JOB_ID}_${SLURM_ARRAY_TASK_ID}
mkdir -p "$TMP"
jupyter nbconvert --to script "$CADERNO" --output-dir "$TMP" --output rodar
python "$TMP/rodar.py"
