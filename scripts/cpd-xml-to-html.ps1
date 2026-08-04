<#
.SYNOPSIS
  Converte um relatório CPD em XML (pmd cpd --format xml) em uma página HTML
  legível, já que o CPD do PMD 7 não tem renderer HTML nativo.

.EXAMPLE
  pwsh scripts/cpd-xml-to-html.ps1 -XmlPath resultados/cpd.xml -HtmlPath resultados/cpd-100.html
#>
param(
    [Parameter(Mandatory = $true)][string]$XmlPath,
    [Parameter(Mandatory = $true)][string]$HtmlPath
)

function Escape-Html([string]$text) {
    return $text -replace '&', '&amp;' -replace '<', '&lt;' -replace '>', '&gt;'
}

[xml]$cpd = Get-Content -Raw -Path $XmlPath
$ns = New-Object System.Xml.XmlNamespaceManager($cpd.NameTable)
$ns.AddNamespace("c", "https://pmd-code.org/schema/cpd-report")

$duplications = $cpd.SelectNodes("//c:duplication", $ns) | Sort-Object { [int]$_.tokens } -Descending

$sections = foreach ($dup in $duplications) {
    $files = $dup.SelectNodes("c:file", $ns) | ForEach-Object {
        "<li><code>$(Escape-Html $_.path)</code> - linha $($_.line) ate $($_.endline)</li>"
    }
    $rawCode = $dup.codefragment."#cdata-section"
    if (-not $rawCode) { $rawCode = $dup.codefragment.InnerText }
    $code = Escape-Html $rawCode
    @"
<section class="dup">
  <h2>$($dup.lines) linhas / $($dup.tokens) tokens</h2>
  <ul>$($files -join "`n")</ul>
  <pre>$code</pre>
</section>
"@
}

$html = @"
<!doctype html>
<html lang="pt-br">
<head>
<meta charset="utf-8">
<title>CPD - blocos duplicados</title>
<style>
  body { font-family: system-ui, sans-serif; max-width: 900px; margin: 2rem auto; padding: 0 1rem; }
  .dup { border: 1px solid #ccc; border-radius: 6px; padding: 1rem; margin-bottom: 1.5rem; }
  pre { background: #f5f5f5; padding: 1rem; overflow-x: auto; border-radius: 4px; }
  code { font-size: 0.9em; }
  h1 { font-size: 1.4rem; }
  h2 { font-size: 1.1rem; margin-top: 0; }
</style>
</head>
<body>
<h1>Blocos duplicados encontrados pelo CPD ($($duplications.Count) no total)</h1>
$($sections -join "`n")
</body>
</html>
"@

Set-Content -Path $HtmlPath -Value $html -Encoding utf8
Write-Output "Gerado: $HtmlPath ($($duplications.Count) blocos)"
