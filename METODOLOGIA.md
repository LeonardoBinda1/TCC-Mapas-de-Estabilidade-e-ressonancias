# Metodologia

Este documento resume o modelo, os critérios e as decisões numéricas dos cadernos. As seções 2 a 9 de cada caderno trazem a discussão completa; o Apêndice B do TCC ([`apendice_B_codigo.tex`](apendice_B_codigo.tex)) mostra os trechos centrais do código.

## 1. Sistema e condições iniciais

| Corpo | Massa | Semieixo (ua) | Excentricidade | $\varpi$ | Anomalia inicial |
|---|---|---|---|---|---|
| Proxima Centauri | 0,12 M☉ | | | | |
| Proxima d | $m_d$ | 0,029 | $e_d \in [0{,}009;\,0{,}9]$, 100 valores | 0 | pericentro (*f* = 0) |
| Proxima b | $m_b$ | 0,049 | $e_b \in [0;\,0{,}9]$, 91 valores | π | pericentro (*f* = 0) |

* Órbitas coplanares ($i = 0$, $\Omega_d = 0$, $\Omega_b = \pi$).
* Unidades do REBOUND: $G = 1$, massas em M☉, distâncias em ua. Todos os tempos do código são medidos em períodos orbitais ($P_d$ ou $P_b$), então a escolha de unidade não afeta o mapa.
* Os elementos passados ao `sim.add` são **jacobianos** (padrão do REBOUND). Os elementos lidos durante a integração (`calculate_orbit(primary=p[0])`) são **astrocêntricos**.
* Grade: `E_D_TODOS = linspace(0.009, 0.9, 100)` e `E_B_TODOS = linspace(0.0, 0.9, 91)`, 9100 pontos. A semente do vetor de desvio do MEGNO é `1000*i + j + 1`.
* `PASSO_GRADE = k` usa um nó a cada *k* em cada eixo (o modo `teste` usa *k* = 4, o que dá 25 × 23 nós).

### Massas

As massas mínimas são $m_d\sin i = 0{,}26\,M_\oplus$ e $m_b\sin i = 1{,}07\,M_\oplus$, e as massas verdadeiras são $m = (m\sin i)/\sin i$ com $i_{\mathrm{obs}} = 133$. O código dos autores usa `np.sin(133.)`, isto é, 133 **radianos**.

| `MASSAS` | $\sin 133$ | $m_d$ | $m_b$ |
|---|---|---|---|
| `'codigo_autores'` (padrão) | 0,869 (radianos) | 0,299 M⊕ | 1,231 M⊕ |
| `'tabela_artigo'` | 0,731 (graus) | 0,356 M⊕ | 1,463 M⊕ |

O padrão é o que gerou a figura publicada: o arquivo `inc-megno.txt` do repositório dos autores registra 0,2992 e 1,2313 M⊕, e cinco pontos da faixa periódica superior da figura só dão ⟨*Y*⟩ = 2 com essas massas (teste da seção 2 do caderno 1).

## 2. Integração

* **Integrador:** WHFast (Rein e Tamayo, 2015) com `safe_mode = False`.
* **MEGNO:** `sim.init_megno(seed)`, calculado pelas equações variacionais. O indicador é

$$
Y(t) = \frac{2}{t}\int_0^t \frac{\dot{\boldsymbol\delta}\cdot\boldsymbol\delta}{\boldsymbol\delta\cdot\boldsymbol\delta}\,s\,\mathrm{d}s,
\qquad
\langle Y\rangle(t) = \frac{1}{t}\int_0^t Y(s)\,\mathrm{d}s .
$$

  Para órbitas regulares, $\langle Y\rangle \to 2$. Para órbitas caóticas, $\langle Y\rangle$ cresce aproximadamente como $\lambda t/2$, em que $\lambda$ é o maior expoente de Lyapunov (Cincotta e Simó, 2000).
* **Ejeção:** `sim.exit_max_distance = 20` ua. Se um corpo ultrapassa esse limite, o REBOUND lança `rebound.Escape`, a integração é interrompida e o ponto recebe $\langle Y\rangle = 10$.
* **Duração:** `N_ORB` órbitas de Proxima b. O artigo de referência usa $10^6$.

### Regras de passo

| Regra | Passo | Caderno |
|---|---|---|
| `'artigo'` | $0{,}05\,P_d$ | 1 e 3 |
| `'pericentro'` | $0{,}05\,\min(T_{p,d},\,T_{p,b})$ | 2 e 3 |

com o tempo de pericentro

$$
T_p = \frac{2\pi}{\dot f_p} = P\,\frac{(1-e)^{3/2}}{(1+e)^{1/2}},
\qquad
\dot f_p = n\,\frac{(1+e)^{1/2}}{(1-e)^{3/2}},
$$

em que $\dot f_p$ é a taxa máxima de variação da anomalia verdadeira (no pericentro). Wisdom (2015) mostra que $dt \lesssim T_p/20$ resolve a passagem pelo pericentro em integradores de Wisdom-Holman. Com $e_d = 0{,}8$, por exemplo, o passo de 5 % do período vale $0{,}75\,T_p$: o planeta varreria cerca de 270° de anomalia verdadeira em um único passo.

O diagnóstico de resolução registrado no caderno 2 é

$$
q = \frac{dt}{0{,}05\,\min\!\big[T_{p,d}(e_{d,\max}),\,T_{p,b}(e_{b,\max})\big]},
$$

que vale 1 enquanto o passo continua adequado na excentricidade máxima atingida e cresce quando a excentricidade aumenta durante a integração. Pontos com $e_{\max} \ge 0{,}9$ são marcados como *excursão extrema* e não são refeitos.

### Repetição das ejeções

Os autores repetem com o IAS15 toda simulação em que o WHFast acusa ejeção. A opção `REPETICAO` controla isso: `'ias15'` (regra dos autores, custo de ~10³ h de CPU na duração completa), `'whfast_pericentro'` (versão rápida: repete com o WHFast e o passo do pericentro) ou `'nenhuma'`.

## 3. Classificação

Cada ponto recebe um código: regular (1,0), caótico (0,5) ou instável (0,0). "Instável" significa apenas escape para além de 20 ua.

| Critério (`CRITERIO`) | Regular quando |
|---|---|
| `'autores'` | $\lvert\langle Y\rangle - 2\rvert \le 0{,}01$ |
| `'unilateral'` (padrão no caderno 3) | $0 \le \langle Y\rangle \le 2{,}01$ |

O critério unilateral não classifica como caóticas as órbitas regulares cujo $\langle Y\rangle$ converge para 2 por baixo, que o critério simétrico rejeita. A justificativa está na seção 5 do caderno 3.

## 4. Curvas analíticas de referência

* **Cruzamento de órbitas:** $e_b > 1 - \dfrac{a_d}{a_b}\,(1 + e_d)$ (o apocentro de d passa do pericentro de b).
* **Hadden e Lithwick (2018):**

$$
e_d + e_b > \left(\frac{a_b}{a_d} - 1\right)\exp\!\left[-2{,}2\,\mu^{1/3}\left(\frac{a_b}{a_b - a_d}\right)^{4/3}\right],
\qquad \mu = \frac{m_d + m_b}{m_\star},
$$

  calculada com as massas mínimas.
* **Fronteira de Hill (Marchal e Bozis, 1982):** o sistema tem estabilidade de Hill garantida se $\beta/\beta_{\mathrm{crit}} > 1$, com

$$
\beta = \frac{-2L^2E\,M_{\mathrm{tot}}}{G^2\,(m_0m_1 + m_0m_2 + m_1m_2)^3},
\qquad
\beta_{\mathrm{crit}} = 1 + \frac{3^{4/3}\,m_1m_2}{m_0^{2/3}(m_1+m_2)^{4/3}} - \frac{m_1m_2\,(11m_1 + 7m_2)}{3\,m_0\,(m_1+m_2)^2},
$$

  em que $E$ e $L$ são a energia e o módulo do momento angular das condições iniciais no centro de massa. A fronteira é o contorno $\beta/\beta_{\mathrm{crit}} = 1$.

  A função `razao_hill_autores` dos cadernos reproduz o programa em C dos autores (`prox_hill_stab.c`), inclusive suas particularidades (seno de 133 radianos, anomalia média 180 passada como radianos, massa da Terra em kg no sistema CGS). O Apêndice B traz uma versão simplificada, `razao_hill`, sem essas particularidades. A diferença entre as duas curvas é menor que 0,007 em $e$.

## 5. Ressonância 11:5

A razão inicial dos períodos, com as massas incluídas, é

$$
\frac{P_b}{P_d} = \left(\frac{a_b}{a_d}\right)^{3/2}\left(\frac{M_\star + m_d}{M_\star + m_b}\right)^{1/2} = 2{,}1963,
$$

a 0,17 % de 11/5 = 2,2. Entre as comensurabilidades com $q \le 15$ e ordem até 13, 11:5 é a mais próxima (a seguinte é 24:11, a 0,66 %).

Para a ressonância $p{:}q$ de ordem $o = p - q$ (aqui $o = 6$), os ângulos ressonantes são

$$
\phi_k = p\,\lambda_b - q\,\lambda_d - k\,\varpi_b - (o - k)\,\varpi_d,
\qquad k = 0, 1, \dots, o,
$$

com $\lambda$ a longitude média e $\varpi$ a longitude do pericentro. Os coeficientes somam zero (regra de d'Alembert), e com os dois planetas no pericentro $\phi_k(0) = (11 - k)\pi$.

As longitudes são desenroladas usando a fase prevista $n_0\,\Delta t$ entre leituras (`_desenrolar`), o que evita saltos de $2\pi$ espúrios. Depois:

| Classe | Condição |
|---|---|
| `preso` | $\lvert\bar R/(p/q) - 1\rvert < 0{,}1\,\lvert R_0/(p/q) - 1\rvert$, em que $\bar R$ é a razão média dos movimentos médios (ajuste linear das longitudes desenroladas) e $R_0$ a razão inicial |
| `trav` (travado) | `preso` e menos de uma volta líquida do ângulo mais lento |
| `libra` | `trav`, semiamplitude menor que 170° e ao menos 2 ciclos |

Os ângulos são lidos a cada `AMOSTRA_RES` órbitas de b (padrão 1). Pontos que ejetam não são analisados. O caderno 3 ainda gera séries temporais de $\phi_k$ para os pontos marcados na Fig. 1 do artigo (estrelas e triângulos).

## 6. Limitações

* A classificação vale para o modelo (dois planetas coplanares, problema de 3 corpos), o critério e o intervalo de integração usados. Estabilidade numérica em tempo finito não é demonstração matemática de estabilidade.
* Em regiões caóticas, o resultado depende do vetor de desvio do MEGNO e de arredondamentos de máquina, e a comparação com a figura publicada é estatística.
* A duração da rodada do TCC ($10^4$ a $10^5$ órbitas de b) é menor que a do artigo ($10^6$), e o ⟨*Y*⟩ de regiões fracamente caóticas pode não ter divergido dentro desse tempo.
