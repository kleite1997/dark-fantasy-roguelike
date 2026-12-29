# Runs the game's own benchmark and, every two seconds beside it, writes down what the computer is doing: how much of the
# processor the game uses, its memory, and the graphics card's load, memory, temperature and clock.
#   medir_fluidez.bat [paragens | 1080 | 1440 | jogo]      with nothing it asks
# Nothing leaves this computer. Nothing of yours is touched or deleted: while it is measured the game keeps its files in
# "pastas_de_teste", beside this script, and never opens your world. The results go to "resultados".
param([string]$Parte = "")
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$c = [Globalization.CultureInfo]::InvariantCulture
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$results = Join-Path $here "resultados"
$homes = Join-Path $here "pastas_de_teste"
try { New-Item -ItemType Directory -Force $results, $homes -ErrorAction Stop | Out-Null }
catch { Write-Host "Nao consigo escrever nesta pasta. Extrai o zip para outra (por exemplo, Documentos) e tenta outra vez."; Read-Host "Enter para fechar"; exit 1 }
if (-not (Test-Path (Join-Path $here "VAELORN.exe"))) { Write-Host "Falta o VAELORN.exe ao lado deste ficheiro. Extrai o zip inteiro."; Read-Host "Enter para fechar"; exit 1 }
$smi = (Get-Command nvidia-smi -ErrorAction SilentlyContinue).Source
$cores = [Environment]::ProcessorCount
$asked = $Parte -eq ""

if ($asked) {
    Write-Host "O que queres medir? O jogo ocupa o ecra e joga sozinho. Fecha outros jogos e nao mexas no rato."
    Write-Host "  1  Paragens: cache fria, fria sem a preparacao dos efeitos, e quente (cerca de 10 minutos)"
    Write-Host "  2  1080p nativo: estradas e 1, 5, 10 e 20 inimigos (cerca de 11 minutos)"
    Write-Host "  3  1440p nativo: o mesmo (cerca de 11 minutos)"
    Write-Host "  4  Como o jogo e agora, com o mundo a 360 linhas numa janela de 1080p (cerca de 11 minutos)"
    $Parte = @{ "1" = "paragens"; "2" = "1080"; "3" = "1440"; "4" = "jogo" }[(Read-Host "Numero")]
}

# One run of the game: its report, and the computer watched beside it.
function Measure-Game([string]$Name, [string]$UserFolder, [string[]]$Options, [string]$Size = "1920x1080") {
    $out = Join-Path $results "$Name.txt"
    $log = Join-Path $results "${Name}_maquina.csv"
    "time,game processor % of all threads,game processor in threads,game memory MB,card %,card memory MB,card C,card MHz" | Out-File $log -Encoding ascii
    Write-Host "A medir: $Name"
    $folder = Join-Path $homes $UserFolder
    New-Item -ItemType Directory -Force $folder | Out-Null
    $mine = $env:APPDATA
    $env:APPDATA = $folder      # only for the game started on the next line
    try { $game = Start-Process (Join-Path $here "VAELORN.exe") -ArgumentList (@("--resolution", $Size, "--", "--size=$Size", "--bench=`"$out`"") + $Options) -PassThru }
    finally { $env:APPDATA = $mine }
    if (-not $game) { Write-Host "O Windows nao deixou abrir o jogo."; exit 1 }
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $cpuWas = 0.0; $was = 0.0
    while (-not $game.HasExited) {
        Start-Sleep -Milliseconds 2000
        $game.Refresh()
        if ($game.HasExited) { break }
        $now = $clock.Elapsed.TotalSeconds
        $cpu = $game.TotalProcessorTime.TotalSeconds
        $threads = ($cpu - $cpuWas) / ($now - $was)
        $cpuWas = $cpu; $was = $now
        $gpu = ",,,"
        if ($smi) { $gpu = ((& $smi --query-gpu=utilization.gpu,memory.used,temperature.gpu,clocks.gr --format=csv,noheader,nounits | Select-Object -First 1) -replace " ", "") }
        [string]::Format($c, "{0},{1:F1},{2:F2},{3:F0},{4}", (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss", $c), 100 * $threads / $cores, $threads, $game.WorkingSet64 / 1MB, $gpu) | Out-File $log -Append -Encoding ascii -ErrorAction SilentlyContinue
    }
    if (Test-Path $out) {
        $cards = (Get-CimInstance Win32_VideoController | ForEach-Object { "$($_.Name) (driver $($_.DriverVersion))" }) -join "; "
        "", "Cards: $cards" | Out-File $out -Append -Encoding ascii
    }
    else { Write-Host "O jogo fechou sem deixar o relatorio $out" }
}

# What was prepared by an earlier run of this resolution must be there before the fights are measured.
function Measure-Fights([string]$Name, [string]$Size, [string[]]$Options) {
    $folder = "quente_${Name}_" + (Get-Item (Join-Path $here "VAELORN.exe")).LastWriteTime.ToString("yyyyMMdd_HHmmss", $c)   # another build prepares its own
    if (-not (Test-Path (Join-Path $homes $folder))) { Measure-Game "${stamp}_${Name}_aquecimento" $folder ($Options + @("--bench-part=fights", "--bench-seconds=2")) $Size }
    Measure-Game "${stamp}_$Name" $folder ($Options + @("--bench-part=fights", "--bench-seconds=60")) $Size
}

switch ($Parte) {
    "paragens" {
        # New numbers each time: shaders this driver has never seen (see ValeBench.salt), in a folder that is empty.
        $salt = [int]((Get-Date) - (Get-Date "2026-01-01")).TotalSeconds
        $all = @("--rows=1080", "--bench-part=stops", "--bench-seconds=60")
        Measure-Game "${stamp}_paragens_1_fria" "${stamp}_a" ($all + "--salt=$salt")
        Measure-Game "${stamp}_paragens_2_fria_sem_preparacao" "${stamp}_b" ($all + @("--salt=$($salt + 1)", "--warm=no"))
        Measure-Game "${stamp}_paragens_3_quente" "${stamp}_a" ($all + "--salt=$salt")
    }
    "1080" { Measure-Fights "1080p" "1920x1080" @("--rows=1080") }
    "1440" { Measure-Fights "1440p" "2560x1440" @("--rows=1440") }
    "jogo" { Measure-Fights "jogo" "1920x1080" @() }
    default { Write-Host "Nao conheco essa parte. Usa: paragens, 1080, 1440 ou jogo."; if ($asked) { Read-Host "Enter para fechar" }; exit 1 }
}
Write-Host "Feito. Os resultados estao em $results"
if ($asked) { Start-Process explorer.exe "`"$results`"" }
