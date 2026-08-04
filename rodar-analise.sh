#!/usr/bin/env bash
# Reproduz a análise PMD + CPD descrita no README.md.
#
# Uso:
#   1. Baixe e descompacte o PMD 7.26.0:
#      https://github.com/pmd/pmd/releases/download/pmd_releases/7.26.0/pmd-dist-7.26.0-bin.zip
#   2. Clone o alvo (histórico raso):
#      git clone --depth 1 https://github.com/WebGoat/WebGoat-Legacy.git
#   3. Ajuste as duas variáveis abaixo e rode este script a partir da raiz deste repositório.

set -euo pipefail

PMD_BIN="${PMD_BIN:-/caminho/para/pmd-bin-7.26.0/bin}"
SRC="${SRC:-/caminho/para/WebGoat-Legacy/src/main/java}"

export PATH="$PMD_BIN:$PATH"

mkdir -p resultados

echo "== PMD quickstart =="
pmd check -d "$SRC" -R rulesets/java/quickstart.xml -f html -r resultados/pmd-quickstart.html --no-fail-on-violation
pmd check -d "$SRC" -R rulesets/java/quickstart.xml -f text -r resultados/pmd-quickstart.txt --no-fail-on-violation
pmd check -d "$SRC" -R rulesets/java/quickstart.xml -f csv  -r resultados/pmd-quickstart.csv --no-fail-on-violation

echo "== PMD ruleset do seminário =="
pmd check -d "$SRC" -R ruleset-seminario.xml -f html -r resultados/pmd-seminario.html --no-fail-on-violation
pmd check -d "$SRC" -R ruleset-seminario.xml -f text -r resultados/pmd-seminario.txt --no-fail-on-violation

echo "== CPD (três limiares de tokens) =="
pmd cpd --minimum-tokens 50  --dir "$SRC" --language java --format text > resultados/cpd-50.txt  || true
pmd cpd --minimum-tokens 100 --dir "$SRC" --language java --format text > resultados/cpd-100.txt || true
pmd cpd --minimum-tokens 150 --dir "$SRC" --language java --format text > resultados/cpd-150.txt || true

echo "Concluído. Relatórios em resultados/"
