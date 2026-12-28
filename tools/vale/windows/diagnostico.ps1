# Runs the game's own benchmark and, once a second beside it, writes down what the computer is doing:
# how much of the processor the game uses, its memory, and the graphics card's load, memory, temperature and clock.
# Nothing leaves this computer: three files are written next to this script.
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$out = Join-Path $here "fluidez.txt"
$log = Join-Path $here "fluidez_maquina.csv"
Remove-Item $out, $log -ErrorAction SilentlyContinue
"" | Out-File $log -Encoding utf8 -ErrorAction SilentlyContinue
if (-not (Test-Path $log)) { Write-Host "Nao consigo escrever nesta pasta. Extrai o zip para outra (por exemplo, Documentos) e tenta outra vez."; Read-Host "Enter para fechar"; exit 1 }
$smi = (Get-Command nvidia-smi -ErrorAction SilentlyContinue).Source
$cores = [Environment]::ProcessorCount
"second,game processor % of all threads,game processor in threads,game memory MB,card %,card memory MB,card C,card MHz" | Out-File $log -Encoding utf8
$game = Start-Process (Join-Path $here "VAELORN.exe") -ArgumentList "--", "--bench=`"$out`"" -PassThru
$clock = [Diagnostics.Stopwatch]::StartNew()
$cpuWas = 0.0; $was = 0.0
$c = [Globalization.CultureInfo]::InvariantCulture
$busy = @(); $card = @()
while (-not $game.HasExited) {
    Start-Sleep -Milliseconds 1000
    $game.Refresh()
    if ($game.HasExited) { break }
    $now = $clock.Elapsed.TotalSeconds
    $cpu = $game.TotalProcessorTime.TotalSeconds
    $threads = ($cpu - $cpuWas) / ($now - $was)
    $cpuWas = $cpu; $was = $now
    $gpu = ",,,"
    if ($smi) {
        $gpu = ((& $smi --query-gpu=utilization.gpu,memory.used,temperature.gpu,clocks.gr --format=csv,noheader,nounits | Select-Object -First 1) -replace " ", "")
        $card += [double]($gpu.Split(",")[0])
    }
    $busy += $threads
    [string]::Format($c, "{0:F0},{1:F1},{2:F2},{3:F0},{4}", $now, 100 * $threads / $cores, $threads, $game.WorkingSet64 / 1MB, $gpu) | Out-File $log -Append -Encoding utf8
}
if (Test-Path $out) {
    $name = (Get-CimInstance Win32_VideoController | ForEach-Object { "$($_.Name) (driver $($_.DriverVersion))" }) -join "; "
    $mean = ($busy | Measure-Object -Average).Average
    $line = [string]::Format($c, "Whole machine, once a second: the game kept {0:F2} of {1} processor threads busy ({2:F1}%)", $mean, $cores, 100 * $mean / $cores)
    if ($card.Count -gt 0) { $line += [string]::Format($c, "; graphics card {0:F0}% on average, {1:F0}% at most", ($card | Measure-Object -Average).Average, ($card | Measure-Object -Maximum).Maximum) }
    else { $line += "; graphics card load not read (nvidia-smi not found)" }
    "", $line, "Cards: $name" | Out-File $out -Append -Encoding utf8
    Start-Process notepad $out
}
