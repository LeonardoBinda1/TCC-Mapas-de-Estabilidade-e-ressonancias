#!/usr/bin/env python3
"""Confere o ambiente e roda uma integracao curta de referencia.

Verifica a versao do REBOUND (3.28.3, a dos autores), importa as bibliotecas dos cadernos e
integra um ponto regular (e_d = 0,009; e_b = 0) por 300 orbitas de Proxima b com o WHFast e o
passo de 0,05 P_d. O MEGNO medio <Y> deve ficar proximo de 2 (movimento regular).
Uso: python scripts/verificar_ambiente.py
"""
import sys

import numpy as np

try:
    import rebound
    import matplotlib
except ImportError as erro:
    sys.exit(f'Biblioteca ausente: {erro}. Rode: pip install -r requirements.txt')

print(f'Python {sys.version.split()[0]} | REBOUND {rebound.__version__} | '
      f'NumPy {np.__version__} | Matplotlib {matplotlib.__version__}')
if rebound.__version__ != '3.28.3':
    print('AVISO: os resultados do TCC foram gerados com o REBOUND 3.28.3 (a versao dos autores). '
          'Instale com: pip install rebound==3.28.3')

M_TERRA, M_ESTRELA = 3.003489348850793e-06, 0.12
s = np.sin(133.)                         # convencao 'codigo_autores' (ver docs/METODOLOGIA.md)
m_d, m_b = 0.26 * M_TERRA / s, 1.07 * M_TERRA / s

sim = rebound.Simulation()
sim.integrator = 'whfast'
sim.ri_whfast.safe_mode = False
sim.add(m=M_ESTRELA)
sim.add(m=m_d, a=0.029, e=0.009, inc=0., Omega=0., pomega=0.)
sim.add(m=m_b, a=0.049, e=0.0, inc=0., Omega=np.pi, pomega=np.pi)
P_d, P_b = sim.particles[1].P, sim.particles[2].P
sim.dt = 0.05 * P_d
sim.move_to_com()
sim.init_megno(seed=1)
sim.exit_max_distance = 20.
sim.integrate(300 * P_b, exact_finish_time=False)
Y = sim.calculate_megno()
print(f'<Y> apos 300 orbitas de b: {Y:.4f} (esperado perto de 2)')
if abs(Y - 2.) < 0.1:
    print('OK: ambiente funcionando.')
else:
    sys.exit('FALHA: <Y> fora do esperado para um ponto regular.')
