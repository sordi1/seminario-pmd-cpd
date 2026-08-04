# Seminário PMD + CPD — Análise Estática em Código Legado

Experimento prático de análise estática de código, produzido para um seminário
acadêmico sobre a ferramenta **PMD** e seu módulo de detecção de duplicação,
o **CPD** (Copy-Paste Detector).

## Ferramenta

- **PMD 7.26.0** — analisador estático multi-linguagem, open source.
- Página oficial de releases: https://github.com/pmd/pmd/releases/tag/pmd_releases%2F7.26.0
- O CPD **não é um download separado**: já vem incluído no mesmo pacote
  (`bin/pmd cpd`). O pacote também inclui o **Rule Designer** (`bin/pmd designer`),
  uma GUI que mostra a AST do código e permite testar expressões XPath.

## Repositório analisado

- **[WebGoat-Legacy](https://github.com/WebGoat/WebGoat-Legacy)**, da OWASP —
  aplicação Java deliberadamente vulnerável, usada aqui apenas como amostra de
  código real com problemas conhecidos de qualidade.
- Crédito: [OWASP Foundation](https://owasp.org/).
- 189 arquivos `.java`, 42.823 linhas de código em `src/main/java`.

> ⚠️ **O código do WebGoat-Legacy nunca foi executado ou compilado neste
> experimento.** Análise estática opera só sobre o texto-fonte; rodar uma
> aplicação deliberadamente vulnerável não é necessário nem seguro.
>
> A pasta `WebGoat-Legacy/` (código de terceiros, licença própria da OWASP) e
> `pmd-bin-7.26.0/` + `pmd-dist-7.26.0-bin.zip` (distribuição binária do PMD)
> estão incluídas neste repositório por opção explícita — o padrão recomendado
> para um repositório de resultados é **não** versionar código de terceiros
> nem binários de ferramentas (aumenta o peso do repo sem necessidade, já que
> ambos podem ser obtidos a partir dos links oficiais acima).

## Como reproduzir

```bash
# 1. Baixar e descompactar o PMD 7.26.0
curl -LO https://github.com/pmd/pmd/releases/download/pmd_releases/7.26.0/pmd-dist-7.26.0-bin.zip
unzip pmd-dist-7.26.0-bin.zip

# 2. Clonar o alvo (histórico raso, somente leitura)
git clone --depth 1 https://github.com/WebGoat/WebGoat-Legacy.git

# 3. Rodar o script (ajuste os caminhos via variáveis de ambiente)
PMD_BIN=./pmd-bin-7.26.0/bin SRC=./WebGoat-Legacy/src/main/java ./rodar-analise.sh
```

No Windows (PowerShell/cmd), use `rodar-analise.bat` com as variáveis
`PMD_BIN` e `SRC` equivalentes.

O ruleset customizado do seminário está em [`ruleset-seminario.xml`](ruleset-seminario.xml),
cobrindo quatro categorias: bugs latentes, código morto, blocos vazios e
complexidade ciclomática (`methodReportLevel = 10`).

> Nota: o PMD 7 renomeou/consolidou algumas regras usadas na versão original
> deste ruleset (PMD 6). `EmptyIfStmt`/`EmptyWhileStmt`/`EmptyTryBlock`/
> `EmptyFinallyBlock`/`EmptyStatementBlock` viraram uma única regra,
> `EmptyControlStatement`; `MissingBreakInSwitch` virou `ImplicitSwitchFallThrough`.

## Números consolidados

| Métrica | Valor |
|---|---|
| Violações no ruleset `quickstart` | 1.700 |
| Violações no ruleset do seminário | 745 |
| Blocos duplicados (CPD, min-tokens 50) | 399 |
| Blocos duplicados (CPD, min-tokens 100) | 144 |
| Blocos duplicados (CPD, min-tokens 150) | 98 |

**Top 10 regras mais violadas (quickstart):**

| # | Regra | Ocorrências |
|---|---|---|
| 1 | UselessParentheses | 354 |
| 2 | CloseResource | 264 |
| 3 | PrimitiveWrapperInstantiation (`new Integer(...)`) | 191 |
| 4 | LiteralsFirstInComparisons | 130 |
| 5 | ControlStatementBraces | 100 |
| 6 | LocalVariableNamingConventions | 97 |
| 7 | VariableCanBeInlined | 51 |
| 8 | EmptyCatchBlock | 49 |
| 9 | PackageCase | 43 |
| 10 | UnnecessaryImport | 40 |

**Ruleset do seminário, por regra:** CloseResource 264, AvoidCatchingGenericException 258,
UnusedAssignment 104, EmptyCatchBlock 49, CyclomaticComplexity 42,
UnusedFormalParameter 8, EmptyControlStatement 7, UnusedPrivateField 6,
UnusedLocalVariable 5, UnusedPrivateMethod 1, CompareObjectsWithEquals 1.

**Maior bloco duplicado:** 93 linhas / 457 tokens — método `getEmployeeProfile(...)`
duplicado entre `lessons/CrossSiteScripting/ViewProfile.java` (linha 85) e
`lessons/RoleBasedAccessControl/ViewProfile.java` (linha 102): a mesma query SQL
e o mesmo mapeamento de `Employee` copiados entre módulos de lições diferentes.

Relatórios completos em [`resultados/`](resultados/), incluindo `cpd.xml`
(saída bruta do CPD em XML, min-tokens 100) e `cpd-100.html` — uma versão
navegável gerada a partir do XML pelo script
[`scripts/cpd-xml-to-html.ps1`](scripts/cpd-xml-to-html.ps1), já que o CPD do
PMD 7 não tem um renderer HTML nativo (só `csv`, `csv_with_linecount_per_file`,
`markdown`, `text`, `vs`, `xml`, `xmlold`).

## Exemplos concretos

**Catch vazio** — `lessons/BlindScript.java:132-135`
```java
catch (IOException e)
{
    // do nothing to hide the error
}
```

**Variável não utilizada** — `lessons/BlindScript.java:184`
```java
String line;
while ((line = rd.readLine()) != null) {
    // Process response if we cared
}
```

**Bloco vazio (while)** — mesmo trecho acima, `lessons/BlindScript.java:185-187`
(o corpo do laço só tem um comentário).

**Comparação de String com `==`** — `lessons/WeakAuthenticationCookie.java:141`
```java
if (loginID != "")
```

**Duplicação lado a lado** (mesmo método, dois pacotes de lição diferentes):
```java
// CrossSiteScripting/ViewProfile.java:85          // RoleBasedAccessControl/ViewProfile.java:102
public Employee getEmployeeProfile(...)            public Employee getEmployeeProfile(...)
{                                                   {
    Employee profile = null;                            Employee profile = null;
    String query = "SELECT * FROM employee...";        String query = "SELECT * FROM employee...";
    Statement answer_statement = ...                    Statement answer_statement = ...
    ResultSet answer_results = ...                       ResultSet answer_results = ...
    // ...93 linhas idênticas...                          // ...93 linhas idênticas...
```

## Análise crítica

**Prós observados:**
- Encontrou problemas reais e relevantes com esforço mínimo (nenhuma execução
  de código, só leitura estática) — 264 recursos JDBC (`Statement`/`ResultSet`/
  `Connection`) potencialmente nunca fechados, 49 catches vazios que escondem
  erros silenciosamente.
- O CPD expôs duplicação estrutural real entre módulos de lições distintas,
  sugerindo oportunidade de extração de uma classe base comum de acesso a dados.
- Ajustar o limiar de tokens do CPD (50 → 100 → 150) muda a granularidade dos
  achados de forma previsível: limiares baixos capturam duplicações menores
  (mais ruído), limiares altos isolam só os blocos maiores e mais óbvios.

**Contras observados:**
- Volume alto de ruído estilístico no `quickstart` (`UselessParentheses`,
  `ControlStatementBraces`, `LocalVariableNamingConventions` somam mais de 550
  das 1.700 violações) — sem triagem, um relatório bruto desmotiva a leitura.
- PMD não entende intenção: não distingue um `catch` vazio deliberado (raro,
  mas existe) de um bug real; cabe a quem revisa decidir.

**Falso positivo candidato:** o PMD classifica a variável `line` em
`lessons/BlindScript.java:184` como `UnusedLocalVariable`, mas ela **é** lida —
na própria condição do laço, `while ((line = rd.readLine()) != null)`. A regra
parece considerar que "usar em um teste de controle de fluxo" não conta como
uso real do valor (já que o corpo do laço não faz nada com ele), o que é uma
escolha de design da regra e não um bug do PMD — mas é um bom exemplo dos
limites de uma análise puramente sintática/de fluxo de dados.

## Estrutura deste repositório

```
.
├── README.md
├── ruleset-seminario.xml     # ruleset customizado usado na análise
├── rodar-analise.sh          # script de reprodução (Linux/macOS)
├── rodar-analise.bat         # script de reprodução (Windows)
├── scripts/
│   └── cpd-xml-to-html.ps1  # converte um relatório CPD em XML para HTML
├── resultados/                # relatórios gerados pelo PMD e pelo CPD
└── demo-simples/               # mini-projeto para a demonstração ao vivo
```
