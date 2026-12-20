# Parâmetros dos cadernos

Todo parâmetro da célula "Parâmetros" de cada caderno pode ser trocado por uma variável de ambiente `PROX_<NOME>`, o que permite rodar os cadernos como script (`jupyter nbconvert --to script`) em cluster sem editá-los. Regras de conversão:

* texto: o valor como está (`PROX_PASSO=pericentro`);
* número inteiro: aceita notação científica (`PROX_N_ORB=1e6` vira 1000000);
* número real: `float`;
* lógico: são verdadeiros `1`, `true`, `sim` e `yes` (sem distinção de maiúsculas); qualquer outro valor é falso.

`ANOMALIA_MEDIA_B` (caderno 3) não tem variável de ambiente: edite o valor no caderno.

## Parâmetros comuns aos três cadernos

| Parâmetro | Padrão | Significado |
|---|---|---|
| `MODO` | `'rodada_tcc'` | Configuração pronta de duração e grade: `'teste'`, `'rodada_tcc'` ou `'artigo'`. |
| `N_ORB` | depende do modo | Duração da integração, em órbitas de Proxima b. |
| `PASSO_GRADE` | depende do modo | 1 = grade completa (100 × 91); *k* usa um nó a cada *k* em cada eixo. |
| `MASSAS` | `'codigo_autores'` | `'codigo_autores'` ou `'tabela_artigo'` (ver [`METODOLOGIA.md`](METODOLOGIA.md), seção 1). |
| `N_PROCESSOS` | núcleos da máquina | Número de processos do `multiprocessing` (contexto `fork`). |
| `TAREFA`, `N_TAREFAS` | 0, 1 | Divisão da grade entre jobs: o job *k* calcula os pontos `TODAS[k::N_TAREFAS]`. |
| `USAR_DRIVE` | `False` | No Colab, grava os resultados no Google Drive (`/content/drive/MyDrive/proxima_estabilidade`). |
| `PASTA` | `'resultados_proxima'` | Pasta de saída (CSV e figuras). |
| `ARQUIVO` | gerado | Nome do CSV. O padrão codifica a configuração (ver [`SAIDAS.md`](SAIDAS.md)). |

### Modos

| `MODO` | Caderno 1 | Caderno 2 | Caderno 3 |
|---|---|---|---|
| `'teste'` | 10⁴ órbitas, grade 25 × 23, `REPETICAO='whfast_pericentro'` | 10⁴ órbitas, grade 25 × 23 | 10⁴ órbitas, grade 25 × 23 |
| `'rodada_tcc'` | 10⁵ órbitas (registro também em 10⁴ e 3×10⁴), grade 100 × 91, `REPETICAO='nenhuma'` | 10⁴ órbitas, grade 100 × 91 | 10⁴ órbitas, grade 100 × 91 |
| `'artigo'` | 10⁶ órbitas, grade 100 × 91, `REPETICAO='ias15'` | 10⁶ órbitas, grade 100 × 91 | 10⁶ órbitas, grade 100 × 91 |

## Caderno 1: `Proxima_1_reproducao_passo_artigo`

| Parâmetro | Padrão | Significado |
|---|---|---|
| `REPETICAO` | depende do modo | O que fazer quando o WHFast ejeta: `'ias15'` (regra dos autores), `'whfast_pericentro'` ou `'nenhuma'`. |
| `REGISTRAR_EM` | `'10000,30000'` no `rodada_tcc` | Lista, separada por vírgulas, de instantes (em órbitas de b) em que ⟨*Y*⟩ é registrado além do final, para estudar a convergência com a duração. |
| `TESTE_MASSAS` | `True` | Seção 2: 10 integrações de 10⁶ órbitas (cerca de 3 min em 2 núcleos) que comparam as duas opções de massa. **Desligue (`PROX_TESTE_MASSAS=0`) em rodadas rápidas.** |
| `VALIDAR_REPETICAO` | `True` | Seção 9: confere com o IAS15 as ilhas de excentricidade alta e a repetição rápida. |

## Caderno 2: `Proxima_2_passo_pericentro`

| Parâmetro | Padrão | Significado |
|---|---|---|
| `REPETICAO` | `'nenhuma'` | `'nenhuma'` ou `'ias15'` (regra dos autores). |
| `AMOSTRA_EMAX` | 10 | Intervalo, em órbitas de b, entre leituras da excentricidade para registrar a máxima atingida. |
| `SEGUNDA_PASSAGEM` | `False` | Se verdadeiro, refaz com passo calculado na excentricidade máxima os pontos em que $q$ passou de `Q_LIMITE` (e que não passaram de $e = 0{,}9$). |
| `Q_LIMITE` | 2,0 | Limiar do diagnóstico $q$ para a segunda passagem. |
| `CSV_PASSO_ARTIGO` | vazio | CSV do caderno 1 usado na comparação da seção 9. Vazio: procura na pasta de resultados um CSV do caderno 1 com a mesma duração. |

## Caderno 3: `Proxima_3_ressonancias_passo_selecionavel`

| Parâmetro | Padrão | Significado |
|---|---|---|
| `PASSO` | `'pericentro'` | **Escolha principal.** `'artigo'` (0,05 *P*<sub>d</sub>) ou `'pericentro'` (0,05 *T*<sub>p</sub>). |
| `REPETICAO` | `'auto'` | `'auto'` vira `'whfast_pericentro'` se `PASSO='artigo'` e `'nenhuma'` se `PASSO='pericentro'`. Também aceita `'ias15'`. |
| `CRITERIO` | `'unilateral'` | Critério de regularidade: `'unilateral'` ou `'autores'`. |
| `RES_P`, `RES_Q` | 11, 5 | Ressonância *p*:*q* acompanhada, no sentido $P_b/P_d \approx p/q$. |
| `AMOSTRA_RES` | 1 | Intervalo, em órbitas de b, entre leituras dos ângulos ressonantes. |
| `SEMIEIXOS` | `'artigo'` | `'artigo'` (0,029 e 0,049 ua) ou `'medidos'` (0,02885 e 0,04856 ua). |
| `ANOMALIA_MEDIA_B` | `None` | `None` mantém o padrão (ambos no pericentro). Um número (radianos) fixa a anomalia média inicial de b. |
| `SERIES` | `True` | Gera as séries temporais dos pontos marcados na figura. |
| `N_SERIE` | 20000 | Duração das séries, em órbitas de b. |

## Exemplos

```bash
# Ressonância 11:5, passo do artigo, 10^5 órbitas, só 20% da grade
PROX_PASSO=artigo PROX_N_ORB=1e5 PROX_PASSO_GRADE=2 jupyter nbconvert --to notebook --execute \
    notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb --output-dir saida

# Outra ressonância (7:3, ordem 4)
PROX_RES_P=7 PROX_RES_Q=3 PROX_MODO=teste jupyter nbconvert --to notebook --execute \
    notebooks/Proxima_3_ressonancias_passo_selecionavel.ipynb --output-dir saida

# Massas da tabela do artigo, no caderno 2
PROX_MASSAS=tabela_artigo PROX_MODO=teste jupyter nbconvert --to notebook --execute \
    notebooks/Proxima_2_passo_pericentro.ipynb --output-dir saida
```
