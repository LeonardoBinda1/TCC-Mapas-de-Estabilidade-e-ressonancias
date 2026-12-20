# Reprodução passo a passo

## 1. Ambiente

```bash
git clone https://github.com/LeonardoBinda1/TCC-Mapas-de-Estabilidade-e-ressonancias.git
cd TCC-Mapas-de-Estabilidade-e-ressonancias
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
python scripts/verificar_ambiente.py
```

A saída esperada termina com `OK: ambiente funcionando.` e `<Y> ... 2.0007`. Se o REBOUND instalado não for o 3.28.3, o script avisa: os resultados do TCC foram gerados com essa versão, e outras versões podem mudar ⟨*Y*⟩ nas regiões caóticas.

Para conferir os três cadernos de ponta a ponta com parâmetros mínimos (cerca de 15 segundos no total):

```bash
bash scripts/teste_rapido.sh
```

## 2. Rodada no Google Colab (a do TCC)

1. Abra o caderno pelo GitHub e escolha *Ambiente de execução > Executar tudo*.
2. Na célula "Parâmetros", ligue `USAR_DRIVE = True` para gravar no Google Drive (pasta `proxima_estabilidade`).
3. Se a sessão cair, execute tudo de novo: os pontos já gravados no CSV são pulados.

Uma sessão gratuita tem 2 núcleos. Tempos em 2 núcleos: caderno 1 cerca de 3 h, caderno 2 cerca de 3 h, caderno 3 cerca de 4 h.

## 3. Rodada local, sem interface

```bash
export MPLBACKEND=Agg
PROX_MODO=rodada_tcc PROX_PASSO=pericentro \
jupyter nbconvert --to notebook --execute \
    notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb \
    --output-dir saida --ExecutePreprocessor.timeout=-1
```

O caderno executado (com as figuras) vai para `saida/` e os CSV para `resultados_proxima/`.

## 4. Rodada em cluster (duração do artigo, 10⁶ órbitas)

**4.1 Disparar as tarefas.** Em SLURM, edite as linhas `#SBATCH` e as variáveis de `scripts/job_slurm.sh` (o número de tarefas em `--array` e em `PROX_N_TAREFAS` deve ser o mesmo) e rode:

```bash
sbatch scripts/job_slurm.sh
```

Em uma máquina única, use `scripts/rodar_tarefas_local.sh <caderno> <N> <pasta>`.

**4.2 Juntar os CSV.** Terminado o array, há um CSV por tarefa (`..._tarefa0.csv`, `..._tarefa1.csv`, ...). Junte-os com o nome **sem** o sufixo `_tarefaK` (o nome que o caderno procura):

```bash
python scripts/juntar_csv.py \
  "resultados_proxima/ressonancia_11-5_passo-pericentro_N1e06_codigo_autores_sx-artigo_rep-nenhuma_tarefa*.csv" \
  -o resultados_proxima/ressonancia_11-5_passo-pericentro_N1e06_codigo_autores_sx-artigo_rep-nenhuma.csv
```

**4.3 Gerar as figuras.** Rode o caderno de novo com a mesma configuração e `PROX_N_TAREFAS=1`. Ele lê o CSV junto, vê que os 9100 pontos já estão calculados (`0 a calcular`) e executa só as células de estatística e figura:

```bash
PROX_MODO=artigo PROX_PASSO=pericentro PROX_N_TAREFAS=1 PROX_PASTA=resultados_proxima \
jupyter nbconvert --to notebook --execute \
    notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb --output-dir saida \
    --ExecutePreprocessor.timeout=-1
```

## 5. Checklist de reprodutibilidade

* [ ] REBOUND 3.28.3 (`rebound.__version__`).
* [ ] Mesmo `MODO`, `N_ORB`, `PASSO_GRADE`, `MASSAS`, `PASSO` e `REPETICAO` (o nome do CSV os codifica).
* [ ] Sementes do MEGNO fixas (1000 *i* + *j* + 1); a ordem dos pontos é embaralhada com a semente 12345, mas isso não afeta os valores.
* [ ] Em regiões regulares e de ejeção rápida, o resultado deve coincidir ponto a ponto. Em regiões caóticas, espere concordância estatística.
* [ ] Conferir, na saída do caderno, a linha com a contagem de pontos regulares, caóticos e instáveis, para comparar com a rodada de referência.

## 6. Problemas comuns

| Sintoma | Causa provável | Solução |
|---|---|---|
| `ImportError: rebound` | REBOUND não instalado | `pip install rebound==3.28.3` |
| Falha ao compilar o REBOUND | Falta compilador C | Linux: `sudo apt install build-essential`; macOS: `xcode-select --install` |
| Avisos de versão do REBOUND | Versão diferente da 3.28.3 | Reinstale a versão exata e reinicie o kernel |
| Caderno 1 demora minutos antes da varredura | `TESTE_MASSAS = True` | `PROX_TESTE_MASSAS=0` |
| `multiprocessing` trava no Windows | O contexto `fork` não existe no Windows | Use WSL2 ou Linux/macOS |
| Pasta de resultados enche | CSV da grade completa e figuras | Apague `resultados_proxima/` (não é versionada) |
