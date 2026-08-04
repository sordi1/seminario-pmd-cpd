@echo off
REM Reproduz a analise PMD + CPD descrita no README.md.
REM
REM Uso:
REM   1. Baixe e descompacte o PMD 7.26.0:
REM      https://github.com/pmd/pmd/releases/download/pmd_releases/7.26.0/pmd-dist-7.26.0-bin.zip
REM   2. Clone o alvo (historico raso):
REM      git clone --depth 1 https://github.com/WebGoat/WebGoat-Legacy.git
REM   3. Ajuste as duas variaveis abaixo e rode este script a partir da raiz deste repositorio.

setlocal

if "%PMD_BIN%"=="" set PMD_BIN=C:\caminho\para\pmd-bin-7.26.0\bin
if "%SRC%"=="" set SRC=C:\caminho\para\WebGoat-Legacy\src\main\java

set PATH=%PMD_BIN%;%PATH%

if not exist resultados mkdir resultados

echo == PMD quickstart ==
pmd check -d "%SRC%" -R rulesets/java/quickstart.xml -f html -r resultados\pmd-quickstart.html --no-fail-on-violation
pmd check -d "%SRC%" -R rulesets/java/quickstart.xml -f text -r resultados\pmd-quickstart.txt --no-fail-on-violation
pmd check -d "%SRC%" -R rulesets/java/quickstart.xml -f csv  -r resultados\pmd-quickstart.csv --no-fail-on-violation

echo == PMD ruleset do seminario ==
pmd check -d "%SRC%" -R ruleset-seminario.xml -f html -r resultados\pmd-seminario.html --no-fail-on-violation
pmd check -d "%SRC%" -R ruleset-seminario.xml -f text -r resultados\pmd-seminario.txt --no-fail-on-violation

echo == CPD (tres limiares de tokens) ==
pmd cpd --minimum-tokens 50  --dir "%SRC%" --language java --format text > resultados\cpd-50.txt
pmd cpd --minimum-tokens 100 --dir "%SRC%" --language java --format text > resultados\cpd-100.txt
pmd cpd --minimum-tokens 150 --dir "%SRC%" --language java --format text > resultados\cpd-150.txt

echo Concluido. Relatorios em resultados\
endlocal
