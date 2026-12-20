# Mapas de estabilidade e ressonância 11:5 do sistema Proxima Centauri

[![Teste rápido](https://github.com/LeonardoBinda1/TCC-Mapas-de-Estabilidade-e-ressonancias/actions/workflows/ci.yml/badge.svg)](https://github.com/LeonardoBinda1/TCC-Mapas-de-Estabilidade-e-ressonancias/actions/workflows/ci.yml)
![Python](https://img.shields.io/badge/python-3.9%2B-blue)
![REBOUND](https://img.shields.io/badge/REBOUND-3.28.3-informational)
![Licença](https://img.shields.io/badge/licen%C3%A7a-MIT-green)

Código computacional do Trabalho de Conclusão de Curso em Física (Bacharelado, UFES) sobre a **estabilidade dinâmica do sistema Proxima Centauri** (Proxima d e Proxima b). O trabalho reproduz o mapa de estabilidade *e*<sub>d</sub> × *e*<sub>b</sub> da Fig. 1 de Livesey, Barnes e Deitrick (2024), avalia o efeito da escolha do passo de integração do WHFast e identifica a ressonância de movimentos médios **11:5** entre os dois planetas nesse mapa.

![Mapa com a ressonância 11:5](figuras/nb3_mapa_ressonancia_passo-pericentro.png)

*Resultado do caderno 3 (passo do pericentro, 10⁴ órbitas de Proxima b, grade 100 × 91). (a) Classes do MEGNO: azul = regular, branco = caótico, vermelho = instável (ejeção), pontilhado = preso na ressonância 11:5. (b) ⟨Y⟩ com o contorno dos pontos presos. (c) Semiamplitude de libração. As linhas pretas são a fronteira de Hill (contínua), o cruzamento de órbitas (traço-ponto) e o critério de Hadden e Lithwick (pontilhada).*

## Sumário

1. [Conteúdo do repositório](#conteúdo-do-repositório)
2. [Os três cadernos](#os-três-cadernos)
3. [Instalação](#instalação)
4. [Início rápido](#início-rápido)
5. [Rodada completa](#rodada-completa)
6. [Rodando em cluster](#rodando-em-cluster)
7. [Parâmetros e saídas](#parâmetros-e-saídas)
8. [Como o método funciona](#como-o-método-funciona)
9. [Pontos que exigem atenção](#pontos-que-exigem-atenção)
10. [Como citar](#como-citar)
11. [Referências](#referências)
12. [Licença](#licença)

## Conteúdo do repositório

```
.
├── README.md                       este arquivo
├── LICENSE                         licença MIT
├── CITATION.cff                    metadados para citação
├── requirements.txt                dependências (pip)
├── environment.yml                 dependências (conda)
├── Makefile                        atalhos: make instalar, make teste, make verificar
├── notebooks/
│   ├── Proxima_1_reproducao_passo_artigo.ipynb
│   ├── Proxima_2_passo_pericentro.ipynb
│   └── Proxima_3_ressonancias_passo_selecionavel.ipynb
├── scripts/
│   ├── verificar_ambiente.py       confere versões e integra um ponto de referência
│   ├── teste_rapido.sh             executa os 3 cadernos com parâmetros mínimos
│   ├── rodar_tarefas_local.sh      divide a grade em tarefas paralelas nesta máquina
│   ├── job_slurm.sh                modelo de job array para cluster SLURM
│   └── juntar_csv.py               concatena os CSV parciais das tarefas
├── docs/
│   ├── METODOLOGIA.md              equações, critérios e decisões numéricas
│   ├── PARAMETROS.md               todos os parâmetros e variáveis PROX_*
│   ├── SAIDAS.md                   colunas dos CSV e arquivos gerados
│   ├── REPRODUCAO.md               passo a passo (Colab, local e cluster)
│   └── apendice_B_codigo.tex       Apêndice B do TCC (descrição do código)
├── figuras/                        figuras geradas pelos cadernos (rodada do TCC)
├── data/                           onde guardar CSV de resultados (ver data/README.md)
└── .github/workflows/ci.yml        teste rápido automático a cada push
```

## Os três cadernos

Os cadernos são independentes e têm a mesma estrutura (parâmetros, constantes, grade, simulação, varredura paralela, classificação, figuras). Cada um acrescenta uma pergunta à anterior.

| Caderno | Pergunta | Passo do WHFast | Duração (`rodada_tcc`) |
|---|---|---|---|
| **1** `Proxima_1_reproducao_passo_artigo` | O código reproduz a Fig. 1 de Livesey et al. (2024)? | 0,05 *P*<sub>d</sub> (regra dos autores) | 10⁵ órbitas de b (registro também em 10⁴ e 3×10⁴) |
| **2** `Proxima_2_passo_pericentro` | O que muda se o passo resolver o pericentro? | 0,05 min(*T*<sub>p,d</sub>, *T*<sub>p,b</sub>) (Wisdom, 2015) | 10⁴ órbitas |
| **3** `Proxima_3_ressonancias_passo_selecionavel` | Onde, no mapa, o sistema está preso na ressonância 11:5? | `PASSO = 'artigo'` ou `'pericentro'` | 10⁴ órbitas |

O caderno 3 é o mais completo: reúne a identificação da comensurabilidade, os ângulos ressonantes, os critérios de travamento e libração, o mapa com as regiões ressonantes, as estatísticas por classe e as séries temporais dos pontos marcados na figura do artigo.

## Instalação

Requer Python 3.9 ou superior (testado em 3.13) e um compilador C (o REBOUND compila uma extensão se não houver binário para o seu sistema). **Use o REBOUND 3.28.3**, a versão dos autores do artigo de referência.

**pip**

```bash
git clone https://github.com/LeonardoBinda1/TCC-Mapas-de-Estabilidade-e-ressonancias.git
cd TCC-Mapas-de-Estabilidade-e-ressonancias
python -m venv venv
source venv/bin/activate            # Windows: venv\Scripts\activate
pip install -r requirements.txt
python scripts/verificar_ambiente.py
```

**conda**

```bash
conda env create -f environment.yml
conda activate proxima
python scripts/verificar_ambiente.py
```

**Google Colab.** Abra o caderno pelo GitHub (*Arquivo > Abrir notebook > GitHub*) e use *Ambiente de execução > Executar tudo*. A primeira célula instala o REBOUND 3.28.3. Para não perder o CSV quando a sessão cai, ligue `USAR_DRIVE = True` na célula de parâmetros.

## Início rápido

O modo `teste` usa 10⁴ órbitas e uma grade reduzida (25 × 23), e roda em poucos minutos em 2 núcleos.

```bash
jupyter lab                                              # abra um caderno e defina MODO = 'teste'
# ou, sem interface:
PROX_MODO=teste jupyter nbconvert --to notebook --execute \
    notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb --output-dir saida
```

Para só conferir se tudo funciona (alguns segundos, sem valor científico):

```bash
make teste        # equivale a bash scripts/teste_rapido.sh
```

## Rodada completa

| Caderno | Modo | Tempo aproximado em 2 núcleos |
|---|---|---|
| 1 | `rodada_tcc` (padrão): 10⁵ órbitas, grade 100 × 91 | cerca de 3 h |
| 2 | `rodada_tcc` (padrão): 10⁴ órbitas, grade 100 × 91 | cerca de 3 h |
| 3 | `rodada_tcc` (padrão): 10⁴ órbitas, grade 100 × 91, passo do pericentro | cerca de 4 h |
| qualquer | `artigo`: 10⁶ órbitas | ordem de 10³ h de CPU (só em cluster) |

Os cadernos gravam cada ponto no CSV assim que ele termina. Se a execução for interrompida, basta rodar de novo: os pontos já calculados são pulados.

## Rodando em cluster

Todo parâmetro dos cadernos pode ser trocado por uma variável de ambiente `PROX_<NOME>`, e a grade pode ser repartida entre jobs com `PROX_TAREFA` e `PROX_N_TAREFAS` (o job *k* calcula um ponto a cada *N*, começando no *k*-ésimo).

```bash
# 4 tarefas na mesma máquina
PROX_PASSO=pericentro scripts/rodar_tarefas_local.sh \
    notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb 4 resultados_proxima

# job array SLURM (edite as linhas #SBATCH antes)
sbatch scripts/job_slurm.sh

# ao final, junte os CSV e rode de novo só as células de figura (PROX_N_TAREFAS=1)
python scripts/juntar_csv.py "resultados_proxima/ressonancia*_tarefa*.csv" \
    -o resultados_proxima/<nome_sem_sufixo_tarefa>.csv
```

O passo a passo, com os nomes de arquivo exatos, está em [`docs/REPRODUCAO.md`](docs/REPRODUCAO.md).

## Parâmetros e saídas

* [`docs/PARAMETROS.md`](docs/PARAMETROS.md) lista cada parâmetro, seu valor padrão em cada caderno e a variável de ambiente correspondente.
* [`docs/SAIDAS.md`](docs/SAIDAS.md) descreve cada coluna dos CSV e cada figura gerada.

Os resultados (CSV e figuras) vão para a pasta `resultados_proxima/` (ou a definida em `PROX_PASTA`), que não é versionada. A pasta [`figuras/`](figuras) guarda as figuras da rodada do TCC, extraídas dos cadernos.

## Como o método funciona

Em resumo (detalhes e equações em [`docs/METODOLOGIA.md`](docs/METODOLOGIA.md)):

1. **Sistema.** Proxima Centauri (0,12 M☉) com os planetas d (*a* = 0,029 ua) e b (*a* = 0,049 ua), coplanares, com $\varpi_d = 0$, $\varpi_b = \pi$ e ambos no pericentro. A grade tem 100 valores de *e*<sub>d</sub> (0,009 a 0,9) e 91 de *e*<sub>b</sub> (0 a 0,9), ou seja, 9100 condições iniciais.
2. **Integração.** REBOUND 3.28.3 com o integrador simplético WHFast e o MEGNO calculado pelas equações variacionais. A semente do vetor de desvio de cada ponto é fixa (1000 *i* + *j* + 1), o que torna ⟨*Y*⟩ reprodutível.
3. **Ejeção.** Se um corpo passa de 20 ua, a integração é interrompida e o ponto recebe ⟨*Y*⟩ = 10.
4. **Classificação.** Regular (⟨*Y*⟩ ≈ 2), caótico ou instável (ejeção), com dois critérios: o simétrico dos autores, |⟨*Y*⟩ − 2| ≤ 0,01, e o unilateral, 0 ≤ ⟨*Y*⟩ ≤ 2,01.
5. **Passo.** O caderno 1 usa 0,05 *P*<sub>d</sub>. Os cadernos 2 e 3 usam 0,05 min(*T*<sub>p,d</sub>, *T*<sub>p,b</sub>), com $T_p = P(1-e)^{3/2}/(1+e)^{1/2}$.
6. **Ressonância 11:5.** Para $\phi_k = 11\lambda_b - 5\lambda_d - k\varpi_b - (6-k)\varpi_d$, com *k* = 0, …, 6, um ponto está preso se a razão média dos movimentos médios converge para 11/5, e libra se, além disso, o ângulo oscila com semiamplitude menor que 170° e ao menos dois ciclos.
7. **Curvas de referência.** Cruzamento de órbitas, critério de Hadden e Lithwick (2018) e fronteira de Hill (Marchal e Bozis, 1982).

## Pontos que exigem atenção

* **Massas.** O artigo de referência descreve massas obtidas com *i* = 133°, mas o código dos autores calcula `np.sin(133.)` (133 radianos), o que dá massas cerca de 16 % menores (0,299 e 1,231 M⊕, em vez de 0,356 e 1,463 M⊕). O parâmetro `MASSAS` escolhe entre `'codigo_autores'` (padrão, a que gerou a figura publicada) e `'tabela_artigo'`. Os argumentos estão na seção 2 de cada caderno.
* **Regiões caóticas não se reproduzem célula a célula.** A trajetória depende de arredondamentos de máquina, então a concordância com a figura publicada ali é estatística (mesmas regiões e frações).
* **Estabilidade numérica não é prova de estabilidade.** Cada classificação vale para o modelo, o critério e o intervalo de integração usados.
* **Duração.** A rodada do TCC usa 10⁴ a 10⁵ órbitas de Proxima b, de um décimo a um centésimo da duração do artigo (10⁶). O modo `artigo` reproduz a duração original.
* **Ejeção.** Nos cadernos, "instável" significa apenas escape para além de 20 ua. Não há detecção de colisões.
* **Figura publicada.** Os cadernos trazem embutidas, em forma compactada, as classes extraídas da Fig. 1 do artigo, para a comparação célula a célula. O PDF do artigo (arXiv:2401.08773) não é distribuído aqui; o caderno 1 só o usa, se o arquivo `2401.08773v1.pdf` existir na pasta, para conferir essa extração.

## Como citar

Se este código for útil, cite o trabalho (ver [`CITATION.cff`](CITATION.cff); o GitHub mostra o botão *Cite this repository*) e o artigo que originou o problema:

> LIVESEY, J. R.; BARNES, R.; DEITRICK, R. Orbital stability and secular dynamics of the Proxima Centauri planetary system. arXiv:2401.08773, 2024.

## Referências

* CINCOTTA, P. M.; SIMÓ, C. Simple tools to study global dynamics in non-axisymmetric galactic potentials. I. *Astronomy and Astrophysics Supplement Series*, v. 147, p. 205-228, 2000.
* HADDEN, S.; LITHWICK, Y. A criterion for the onset of chaos in systems of two eccentric planets. *The Astronomical Journal*, v. 156, n. 3, p. 95, 2018.
* LIVESEY, J. R.; BARNES, R.; DEITRICK, R. Orbital stability and secular dynamics of the Proxima Centauri planetary system. arXiv:2401.08773, 2024. Código: https://github.com/jrlivesey/ProximaStability.
* MARCHAL, C.; BOZIS, G. Hill stability and distance curves for the general three-body problem. *Celestial Mechanics*, v. 26, p. 311-333, 1982.
* REIN, H.; LIU, S.-F. REBOUND: an open-source multi-purpose N-body code for collisional dynamics. *Astronomy & Astrophysics*, v. 537, A128, 2012.
* REIN, H.; SPIEGEL, D. S. IAS15: a fast, adaptive, high-order integrator for gravitational dynamics. *Monthly Notices of the Royal Astronomical Society*, v. 446, p. 1424-1437, 2015.
* REIN, H.; TAMAYO, D. WHFAST: a fast and unbiased implementation of a symplectic Wisdom-Holman integrator. *Monthly Notices of the Royal Astronomical Society*, v. 452, p. 376-388, 2015.
* WISDOM, J. Resolving the pericenter. *The Astronomical Journal*, v. 150, n. 4, p. 127, 2015.
* WISDOM, J.; HOLMAN, M. Symplectic maps for the n-body problem. *The Astronomical Journal*, v. 102, p. 1528-1538, 1991.

## Licença

Código distribuído sob a licença MIT (arquivo [`LICENSE`](LICENSE)). Os dados do sistema Proxima Centauri e a figura publicada reconstruída pertencem às fontes citadas.
