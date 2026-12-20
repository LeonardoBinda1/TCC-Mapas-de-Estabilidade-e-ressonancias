.PHONY: instalar verificar teste limpar ajuda

ajuda:
	@echo "make instalar   instala as dependências (pip)"
	@echo "make verificar  confere versões e integra um ponto de referência"
	@echo "make teste      executa os 3 cadernos com parâmetros mínimos"
	@echo "make limpar     apaga resultados e caches locais"

instalar:
	pip install -r requirements.txt

verificar:
	python scripts/verificar_ambiente.py

teste:
	bash scripts/teste_rapido.sh

limpar:
	rm -rf resultados_proxima .ipynb_checkpoints
