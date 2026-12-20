# Saídas dos cadernos

Tudo é gravado em `PASTA` (padrão `resultados_proxima/`).

## Nomes de arquivo

| Caderno | CSV |
|---|---|
| 1 | `passo_artigo_N{N_ORB}_{MASSAS}_rep-{REPETICAO}.csv` |
| 2 | `passo_pericentro_N{N_ORB}_{MASSAS}.csv` |
| 3 | `ressonancia_{p}-{q}_passo-{PASSO}_N{N_ORB}_{MASSAS}_sx-{SEMIEIXOS}[_Mb{fase}]_rep-{REPETICAO}.csv` |

`N{N_ORB}` usa notação científica (`N1e04` = 10⁴ órbitas). Com `N_TAREFAS > 1`, cada tarefa grava `<nome>_tarefa{K}.csv`.

## Colunas comuns

| Coluna | Significado |
|---|---|
| `i`, `j` | Índices do ponto na grade (`i`: *e*<sub>d</sub>, 0 a 99; `j`: *e*<sub>b</sub>, 0 a 90). |
| `e_d`, `e_b` | Excentricidades iniciais. |
| `Y` | ⟨*Y*⟩ final do MEGNO (10 se houve ejeção). |
| `ejetou` | 1 se o resultado final é uma ejeção (corpo além de 20 ua), 0 caso contrário. |
| `integrador_final` | Integrador que produziu o resultado: `whfast` ou `ias15`. |
| `dt_Pd` | Passo usado, em unidades de $P_d$. |
| `cpu_s` | Tempo de CPU do ponto, em segundos. |

## Caderno 1

`Y_whfast`, `ejetou_whfast`, `t_whfast`, `dE_whfast`: resultado da primeira integração (WHFast): ⟨*Y*⟩, ejeção, tempo alcançado (órbitas de b) e erro relativo de energia. `t_repeticao`, `dE_repeticao`: o mesmo para a repetição, quando existe (vazios caso contrário). Se `REGISTRAR_EM` não é vazio, há também uma coluna `Y_em_<N>` com ⟨*Y*⟩ em cada instante *N* (em órbitas de b) anterior ao final.

## Caderno 2

| Coluna | Significado |
|---|---|
| `passagem` | 1 ou 2 (2 = o ponto foi refeito com o passo da excentricidade máxima). |
| `q` | Diagnóstico de resolução do pericentro (1 = passo adequado; maior = passo grosseiro na excentricidade máxima). |
| `emax_d`, `emax_b` | Maiores excentricidades lidas durante a integração. |
| `Y_p1`, `ejetou_p1`, `q_p1` | ⟨*Y*⟩, ejeção e $q$ da primeira passagem. |
| `t_fim` | Tempo final alcançado, em órbitas de b. |
| `dE` | Erro relativo de energia ao final (vazio se houve ejeção). |

## Caderno 3

| Coluna | Significado |
|---|---|
| `ejetou_whfast` | Ejeção na primeira integração. |
| `preso` | 1 se a razão média dos movimentos médios convergiu para $p/q$ (critério da seção 5 de [`METODOLOGIA.md`](METODOLOGIA.md)). |
| `trav` | 1 se `preso` e menos de uma volta líquida do ângulo mais lento. |
| `libra` | 1 se `trav`, semiamplitude < 170° e ao menos 2 ciclos. |
| `k` | Índice *k* do ângulo $\phi_k$ de menor número de voltas ("ângulo mais lento"); −1 se não analisado. |
| `voltas` | Número líquido de voltas de $\phi_k$ durante a integração. |
| `amp` | Semiamplitude de $\phi_k$ em torno do centro, em graus. |
| `ciclos` | Número de ciclos de oscilação de $\phi_k$. |
| `Rbar`, `R0` | Razão média e razão inicial dos períodos ($P_b/P_d$). |
| `emax_d`, `emax_b` | Maiores excentricidades lidas. |
| `t_fim` | Tempo final alcançado, em órbitas de b. |

## Figuras geradas

| Arquivo | Caderno | Conteúdo |
|---|---|---|
| `fig1_passo_artigo.png` | 1 | Mapa no formato da Fig. 1 do artigo (classes e ⟨*Y*⟩). |
| `fig1_publicada_reconstruida.png` | 1 | Fig. 1 publicada, reconstruída dos dados extraídos do PDF. |
| `comparacao_publicada_passo_artigo.png` | 1 | Comparação célula a célula com a figura publicada. |
| `origem_resultado_passo_artigo.png` | 1 | De onde vem cada ponto (WHFast, repetição). |
| `convergencia_duracao_passo_artigo.png` | 1 | Convergência com a duração (`REGISTRAR_EM`). |
| `fig1_passo_pericentro.png` | 2 | Mapa com o passo do pericentro. |
| `qualidade_passo_pericentro.png` | 2 | Diagnóstico $q$ e excentricidades máximas. |
| `comparacao_publicada_passo_pericentro.png` | 2 | Comparação com a figura publicada. |
| `artigo_x_pericentro.png` | 2 | Passo do artigo contra passo do pericentro, na mesma duração. |
| `mapa_ressonancia_passo-{PASSO}.png` | 3 | Classes, ⟨*Y*⟩ e amplitude de libração, com a região presa na 11:5. |
| `publicada_com_ressonancia_passo-{PASSO}.png` | 3 | Classes da figura publicada com a região presa sobreposta. |
| `series_passo-{PASSO}.png` | 3 | Séries temporais de $\phi_k$ dos pontos marcados. |

Cores dos mapas de classes: azul = regular, branco = caótico, vermelho = instável (ejeção).

A pasta [`../figuras/`](../figuras) guarda as figuras da rodada do TCC (prefixos `nb1_`, `nb2_`, `nb3_` indicam o caderno).
