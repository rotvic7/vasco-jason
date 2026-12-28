#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Jogo,
    [Parameter(Mandatory=$true)][string]$WardrobeExe,
    [ValidateSet('preta','branca','amarela')][string]$Camisa,
    [switch]$SomentePreparar
)

$ErrorActionPreference = 'Stop'
$vrock = @{ '896dc4c8d20096b3' = @('decorations_3_3.ttpf',897) }
$camisas = @{
    preta   = @{ Versao = '2.1'; Recorte = $true;  Arquivos = $vrock }
    branca  = @{ Versao = '2.2'; Recorte = $true;  Arquivos = $vrock }
    amarela = @{ Versao = '2.2'; Recorte = $false; Arquivos = @{
        '598539cbaacf851f' = @('decorations_3_3.ttpf',581)
        '48c0021f67978d21' = @('decorations_1_3.ttpf',506)
    } }
}
if (-not $Camisa) {
    $achadas = @($camisas.Keys | Where-Object {
        Test-Path -LiteralPath (Join-Path $PSScriptRoot "Pacotes\Vasco-Jason-$_-v$($camisas[$_].Versao).zip")
    })
    $Camisa = if ($achadas.Count -eq 1) { $achadas[0] } else { 'preta' }
}
$VersaoPacote = $camisas[$Camisa].Versao
$arquivos = $camisas[$Camisa].Arquivos

function Confirmar-JogoFechado {
    if (Get-Process -Name vodka,game_scarlett_master,larp -ErrorAction SilentlyContinue) {
        throw 'Feche o jogo e o launcher antes de continuar.'
    }
}

function Confirmar-Textura([string]$Arquivo, [string]$Chave, [int]$Linha) {
    $reader = [IO.BinaryReader]::new([IO.File]::OpenRead($Arquivo))
    try {
        $reader.BaseStream.Position = 16
        $offset = ($reader.ReadUInt64() -band 0x3ffffff) -shl 8
        $reader.BaseStream.Position = $offset
        if ([Text.Encoding]::ASCII.GetString($reader.ReadBytes(4)) -ne 'ETPF') {
            throw "Catalogo TTPF incompativel em $Arquivo"
        }
        $reader.BaseStream.Position = $offset + 8
        $count = $reader.ReadUInt32()
        if ($Linha -ge $count) { throw "Linha $Linha ausente em $Arquivo" }
        $reader.BaseStream.Position = $offset + 16 + 16L * $count + 8L * $Linha
        if ($reader.ReadUInt64() -ne [Convert]::ToUInt64($Chave,16)) {
            throw "A textura esperada nao esta na linha $Linha de $Arquivo"
        }
    } finally {
        $reader.Dispose()
    }
}

if (-not $SomentePreparar) { Confirmar-JogoFechado }
$raizJogo = (Resolve-Path -LiteralPath $Jogo).Path
$editor = (Resolve-Path -LiteralPath $WardrobeExe).Path
$peds = Join-Path $raizJogo 'data\ttdb\peds'
if (-not (Test-Path -LiteralPath $peds -PathType Container)) {
    throw 'Informe a pasta do jogo que contem data\ttdb\peds.'
}
$pacote = Join-Path $PSScriptRoot "Pacotes\Vasco-Jason-$Camisa-v$VersaoPacote.zip"
if (-not (Test-Path -LiteralPath $pacote -PathType Leaf)) {
    throw "Pacote nao encontrado: $pacote"
}
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$trabalho = Join-Path $peds "Vasco-Jason-$Camisa-$stamp"
New-Item -ItemType Directory -Path $trabalho | Out-Null
$extracao = Join-Path $trabalho 'Pacote'
Expand-Archive -LiteralPath $pacote -DestinationPath $extracao
$lista = Get-Content -Raw -LiteralPath (Join-Path $extracao 'vicerpf-mod.json') | ConvertFrom-Json
if ($lista.build -ne '1.0.2.1') { throw 'Pacote de outra build.' }
if ($lista.version -ne $VersaoPacote) { throw "Pacote de versao diferente de $VersaoPacote." }
if ($lista.author -ne 'rotvic7') { throw 'Autor inesperado no pacote.' }
if (@($lista.files).Count -ne $arquivos.Count) { throw 'Quantidade de texturas inesperada no pacote.' }
$alteracoes = @(foreach ($member in $lista.files) {
    $name = [IO.Path]::GetFileNameWithoutExtension($member)
    if (-not $arquivos.ContainsKey($name)) { throw "Textura desconhecida $member" }
    $ref = $arquivos[$name]
    if ($member -ne "data/ttdb/peds/$($ref[0])/$name.png") { throw "Caminho inesperado $member" }
    $original = Join-Path $peds $ref[0]
    Confirmar-Textura $original $name $ref[1]
    $shaOriginal = (Get-FileHash -LiteralPath $original).Hash
    $pronto = Join-Path $trabalho "$($ref[0]).pronto"
    $imagem = Join-Path $extracao ($member -replace '/','\')
    & $editor world-build $original $pronto $ref[1] $imagem
    if ($LASTEXITCODE -ne 0) { throw "Falha em $($ref[0])" }
    $leitura = Join-Path $trabalho "$name.png"
    & $editor world-read $pronto $leitura $ref[1]
    if ($LASTEXITCODE -ne 0) { throw "Falha ao validar $name" }
    [pscustomobject]@{
        Original = $original
        ShaOriginal = $shaOriginal
        Pronto = $pronto
        ShaPronto = (Get-FileHash -LiteralPath $pronto).Hash
        Backup = (Join-Path $trabalho "$($ref[0]).original")
    }
})
if ($camisas[$Camisa].Recorte) {
    $data = Join-Path $raizJogo 'data.rpf'
    $hashData = (Get-FileHash -LiteralPath $data).Hash
    $dataPronta = Join-Path $trabalho 'data.rpf.pronto'
    & python (Join-Path $PSScriptRoot 'preparar-recorte.py') $data $dataPronta
    if ($LASTEXITCODE -ne 0) { throw 'Falha na preparacao de data.rpf.' }
    $alteracoes += [pscustomobject]@{
        Original = $data
        ShaOriginal = $hashData
        Pronto = $dataPronta
        ShaPronto = (Get-FileHash -LiteralPath $dataPronta).Hash
        Backup = (Join-Path $trabalho 'data.rpf.original')
    }
}
if ($SomentePreparar) {
    Write-Host "Textura preparada e verificada em $trabalho. O jogo nao foi alterado."
    return
}
$aplicados = [Collections.Generic.List[object]]::new()
try {
    foreach ($a in $alteracoes) {
        Confirmar-JogoFechado
        if ((Get-FileHash -LiteralPath $a.Original).Hash -ne $a.ShaOriginal) {
            throw "O arquivo mudou durante a preparacao $($a.Original)"
        }
        [IO.File]::Replace($a.Pronto, $a.Original, $a.Backup)
        $aplicados.Add($a)
        if ((Get-FileHash -LiteralPath $a.Original).Hash -ne $a.ShaPronto) {
            throw "A verificacao da gravacao falhou em $($a.Original)"
        }
    }
} catch {
    for ($i = $aplicados.Count - 1; $i -ge 0; $i--) {
        $a = $aplicados[$i]
        [IO.File]::Replace($a.Backup, $a.Original, ($a.Backup + '.revertido'))
    }
    throw
}
Write-Host "Camisa $Camisa do Vasco instalada. Copia do que havia antes em $trabalho."
