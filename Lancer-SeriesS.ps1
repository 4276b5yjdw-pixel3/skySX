# Vice-Tay en Series S ou X, tout precharge, multi-coeur regle pour un i5-12400F et une carte 8 Go.
# 1. Shaders : traduits a l'avance (sautes si la build et les reglages n'ont pas change).
# 2. Pipelines : chaque pipeline que le jeu a cree dans les parties precedentes (carnet
#    VICTORY_PIPELINE_BOOK=1) est compile a l'avance, dans des processus a part.
# 3. Le jeu, avec les memes reglages (les shaders et pipelines dependent de certains d'entre eux).
# Cache et sauvegardes : %LOCALAPPDATA%\victory-vicetay (pas ceux d'AnyXboxX).
#   -RayTracing  la lumiere indirecte du jeu (interieurs eclaires), environ un tiers plus lent
#   -Windowed    une fenetre au lieu du plein ecran (F11 bascule en jeu)
#   -SkipWarm    lance le jeu sans precharger
#   -PreloadOnly precharge sans lancer le jeu
#   -Console     series-s (par defaut) ou series-x
#   -FullWarm    compile TOUS les pipelines du carnet (~84 000, environ 3 h a 7 par seconde) au lieu
#                de ceux que les parties ont vraiment dessines (--used, quelques minutes)
#   -Resolution  la taille d'ecran annoncee au jeu (1920x1080 par defaut ; sans elle, 3840x2160)
#   -GameDir     le dossier de ta copie du jeu (game_scarlett_master.exe) ; par defaut
#                VICTORY_GAME_DIR, sinon le dossier "gta vi" a cote de ce depot
#   -SmoothMotion  NVIDIA Smooth Motion (generation d'images du pilote, RTX 40/50) : le jeu tourne
#                par une copie, victory-sm.exe, la seule pour qui le pilote l'active
#                (tools\smooth-motion) ; victory.exe reste sans, pour comparer
param([switch]$RayTracing, [switch]$Windowed, [switch]$SkipWarm, [switch]$PreloadOnly, [switch]$FullWarm,
    [switch]$SmoothMotion,
    [string]$Resolution = '1920x1080',
    [ValidateSet('series-s', 'series-x')][string]$Console = 'series-s',
    [string]$GameDir = $(if ($env:VICTORY_GAME_DIR) { $env:VICTORY_GAME_DIR } else { Join-Path (Split-Path $PSScriptRoot) 'gta vi' }))
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$victory = Join-Path $repo 'target\diag\victory.exe'
$exe = Join-Path $GameDir 'game_scarlett_master.exe'
if (-not (Test-Path $victory)) { throw "Pas de $victory : compile Vice-Tay d'abord (README)." }
if (-not (Test-Path $exe)) { throw "Pas de $exe : donne le dossier du jeu avec -GameDir." }
$root = Join-Path $env:LOCALAPPDATA 'victory-vicetay'
$logs = Join-Path $root 'logs'
New-Item -ItemType Directory -Force $logs | Out-Null

$settings = [ordered]@{
    # Les reglages de base de scripts\play.ps1.
    VICTORY_TEXTURE_NO_WAIT = '1'; VICTORY_RELAY = '2'; VICTORY_WIDE_BACK = '1'; VICTORY_CARD_REHASH_RUNS = '1'
    VICTORY_JOIN_COPIES = '1'; VICTORY_INDIRECT_WINDOW = '1'; VICTORY_RELAY_COPY = '1'; VICTORY_CARD_STEPS = '2'
    VICTORY_TITLE_PRIORITIES = '0'; VICTORY_SHOW_AFTER = '1'; VICTORY_AMBIENT = '0.8'; VICTORY_D3D12_DRED = 'light'
    # NVIDIA (play.ps1) : les programmes wave64 que la carte prend en forme large, et l'ordre des remplissages.
    # La liste ne s'applique qu'avec VICTORY_WAVE_WIDE=1 (emit/mod.rs, 538bf96), que play.ps1 ne met pas :
    # sans lui ces quatre programmes ne se traduisent pas et leurs dessins sont perdus.
    VICTORY_WAVE_WIDE = '1'
    VICTORY_WAVE_WIDE_ONLY = '6f225b641c5b0708,5dc3b25986622949,369cbe906ea72764,2cc4c197ee29e291'
    VICTORY_PLACED_ORDER = '1'
    # Multi-coeur : listes traduites par des fils a part (THIN, qui fait aussi les envois
    # asynchrones), retour des resultats, ecritures sous les vols, pages, pipelines.
    # Regle pour 6 coeurs / 12 fils (play.ps1 : 12/8/6 sur 16 coeurs, 8/6/4 sur 8).
    VICTORY_THIN = '1'; VICTORY_ASYNC_SUBMIT = '1'
    VICTORY_THIN_THREADS = '6'; VICTORY_UNDER_THREADS = '4'; VICTORY_LAND_THREADS = '3'
    VICTORY_MAP_THREADS = '1'; VICTORY_PIPELINE_WORKERS = '3'
    VICTORY_JOIN_PARTS = '8'; VICTORY_UPLOAD_AHEAD = '1'; VICTORY_INDIRECT_BATCH = '2'
    # Carte 8 Go : les reserves de notre preset "8 GB card" (1024 Mo de copies, 256 de fenetres).
    VICTORY_CARD_BUFFERS_MIN_KB = '64'; VICTORY_CARD_BUFFERS_MB = '1024'; VICTORY_CARD_WINDOWS_MB = '256'
    # RAM : plafond des copies de fenetres de la memoire du jeu (2,7 a 3,9 Go mesures le 27/11).
    # Vice-Tay ne l'applique que quand la RAM du PC est sous tension (moins de 4 Go libres ou
    # moins de 2 Go reservables, shadow.rs window_budget) : il lache alors les plus vieilles
    # copies que rien n'utilise, refaites si le jeu les relit. Sans ce reglage : plus de plafond.
    VICTORY_WINDOW_BUDGET_MB = '2048'
    # Le carnet de pipelines, pour les compiler a l'avance a la prochaine partie.
    VICTORY_PIPELINE_BOOK = '1'
    VICTORY_PANEL = '1'
}
if ($RayTracing) { $settings.VICTORY_BVH_BUILDER = '1' }
if (-not $Windowed) { $settings.VICTORY_FULLSCREEN = '1' }

Get-ChildItem Env:VICTORY_* | ForEach-Object { Remove-Item "Env:$($_.Name)" }
foreach ($k in $settings.Keys) { Set-Item "Env:$k" $settings[$k] }
# Les chemins (sans victory.toml) : ils ne changent ni les shaders ni le repere ci-dessous.
$env:VICTORY_GAME_DIR = $GameDir
$env:VICTORY_CACHE_DIR = Join-Path $root 'cache'
$env:VICTORY_DATA_DIR = Join-Path $root 'data'
Push-Location $repo   # un victory.toml eventuel est lu ici ; les variables ci-dessus passent avant
try {
    if (-not $SkipWarm) {
        # Shaders : refaits quand la build ou les reglages changent.
        $item = Get-Item $victory
        $stamp = "$($item.Length):$($item.LastWriteTimeUtc.Ticks)`n" + (($settings.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join "`n")
        $marker = Join-Path $root 'shaders-done.txt'
        if (-not (Test-Path $marker) -or (Get-Content $marker -Raw) -ne $stamp) {
            Write-Host 'Traduction des shaders...'
            $env:VICTORY_LOG_FILE = Join-Path $logs 'shaders.log'
            & $victory shaders
            if ($LASTEXITCODE -ne 0) { throw "victory shaders a echoue ($LASTEXITCODE)" }
            Set-Content -Path $marker -Value $stamp -NoNewline
        } else {
            Write-Host 'Shaders deja traduits pour cette build et ces reglages.'
        }
        # Pipelines : chacun de ceux du carnet qui n'est pas encore fait.
        Write-Host 'Pipelines du carnet...'
        New-Item -ItemType Directory -Force (Join-Path $root 'cache\pipelines') | Out-Null
        $env:VICTORY_LOG_FILE = Join-Path $logs 'warm.log'
        if ($FullWarm) { & $victory warm } else { & $victory warm --used }
        if ($LASTEXITCODE -ne 0) { Write-Host "victory warm a fini avec $LASTEXITCODE ; le jeu se lance quand meme." }
    }
    if ($PreloadOnly) { Write-Host 'Prechargement fini.'; return }
    $env:VICTORY_DISPLAY_MODE = $Resolution
    # La taille que le jeu rend vraiment vient de ses reglages (3840x2160 sur Series X) :
    # VICTORY_OUTPUT la change dans son code (victory-loader resolution.rs, build 1.0.2.1).
    # Tailles acceptees : 1280x720, 1664x936, 1920x1080, 2560x1440, 3840x2160.
    $env:VICTORY_OUTPUT = $Resolution
    $env:VICTORY_LOG_FILE = Join-Path $logs ("game-{0:yyyyMMdd-HHmmss}.log" -f (Get-Date))
    $game = $victory
    if ($SmoothMotion) {
        # La meme build sous un autre nom : le pilote range Smooth Motion par nom d'exe.
        $game = Join-Path (Split-Path $victory) 'victory-sm.exe'
        if (-not (Test-Path $game) -or (Get-Item $game).LastWriteTimeUtc -lt (Get-Item $victory).LastWriteTimeUtc) {
            Copy-Item $victory $game -Force
        }
        $tool = Join-Path $repo 'tools\smooth-motion\target\release\smooth-motion.exe'
        if (Test-Path $tool) { & $tool victory-sm.exe on } else { Write-Host "Pas de $tool : Smooth Motion a activer dans l'application NVIDIA pour victory-sm.exe." }
    }
    Write-Host "Jeu en $Console$(if ($SmoothMotion) { ' avec Smooth Motion' }). Journal : $env:VICTORY_LOG_FILE"
    & $game run $exe --console $Console --execute
} finally {
    Pop-Location
}
