#!/usr/bin/env python3
"""Junta os CSV parciais gerados por jobs paralelos (sufixo _tarefaK) em um unico CSV.

O cabecalho se repete em cada arquivo parcial e e escrito uma so vez. Linhas duplicadas
(mesmo par i, j) sao descartadas, ficando a primeira. O resultado e ordenado por (i, j).

Uso:
    python scripts/juntar_csv.py "resultados_proxima/ressonancia_11-5_*_tarefa*.csv" \
        -o resultados_proxima/ressonancia_11-5_passo-pericentro_N1e04_codigo_autores_sx-artigo_rep-nenhuma.csv

O nome de saida deve ser o nome do arquivo SEM o sufixo _tarefaK, que e o que o caderno
procura quando roda de novo com PROX_N_TAREFAS=1 (so as celulas de figura precisam rodar).
"""
import argparse
import csv
import glob
import sys


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('padrao', help='padrao glob dos CSV parciais (entre aspas)')
    ap.add_argument('-o', '--saida', required=True, help='CSV de saida')
    args = ap.parse_args()

    arquivos = sorted(f for f in glob.glob(args.padrao) if f != args.saida)
    if not arquivos:
        sys.exit(f'Nenhum arquivo encontrado para o padrao: {args.padrao}')

    campos, linhas = None, {}
    for nome in arquivos:
        with open(nome, newline='') as f:
            leitor = csv.DictReader(f)
            if leitor.fieldnames is None:
                continue
            if campos is None:
                campos = leitor.fieldnames
            elif leitor.fieldnames != campos:
                sys.exit(f'Cabecalho diferente em {nome}: os arquivos sao de rodadas diferentes.')
            for linha in leitor:
                linhas.setdefault((int(linha['i']), int(linha['j'])), linha)

    with open(args.saida, 'w', newline='') as f:
        escritor = csv.DictWriter(f, fieldnames=campos)
        escritor.writeheader()
        for chave in sorted(linhas):
            escritor.writerow(linhas[chave])
    print(f'{len(arquivos)} arquivos, {len(linhas)} pontos distintos -> {args.saida}')


if __name__ == '__main__':
    main()
