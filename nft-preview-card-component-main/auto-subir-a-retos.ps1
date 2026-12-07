[CmdletBinding()]
param(
    [switch]$Once
)

$ErrorActionPreference = 'Stop'

$script:ProjectPath = [System.IO.Path]::GetFullPath($PSScriptRoot).TrimEnd('\', '/')
$script:FolderName = (Get-Item -LiteralPath $script:ProjectPath).Name
$script:TargetRemote = 'https://github.com/programmigproof/retos-Frontend.git'
$script:TargetBranch = 'main'
$script:QuietSeconds = 4
$script:ExcludedParts = @('.git', '.vscode', '.idea', 'node_modules')

if (-not $env:LOCALAPPDATA) {
    throw 'No se encontró la carpeta local de datos de Windows (LOCALAPPDATA).'
}

$script:CacheRoot = Join-Path (Split-Path -Parent $script:ProjectPath) '.retos-frontend-sync'
$script:RepoRoot = Join-Path $script:CacheRoot $script:FolderName
$script:ProjectPrefix = $script:ProjectPath + [System.IO.Path]::DirectorySeparatorChar

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    & git -C $script:RepoRoot @Arguments
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        throw "Falló git $($Arguments -join ' ') (código $exitCode)."
    }
}

function Test-ExcludedPath {
    param([string]$RelativePath)

    foreach ($part in ($RelativePath -split '[\\/]')) {
        if ($part -in $script:ExcludedParts) {
            return $true
        }
    }

    return $false
}

function Get-ProjectRelativePath {
    param([string]$FullPath)

    $full = [System.IO.Path]::GetFullPath($FullPath)
    if (-not $full.StartsWith($script:ProjectPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $null
    }

    return $full.Substring($script:ProjectPrefix.Length).Replace('\', '/')
}

function Initialize-RemoteRepository {
    if (-not (Test-Path -LiteralPath $script:RepoRoot)) {
        New-Item -ItemType Directory -Path $script:CacheRoot -Force | Out-Null
        & git clone --branch $script:TargetBranch --single-branch $script:TargetRemote $script:RepoRoot
        $cloneExitCode = $LASTEXITCODE
        if ($cloneExitCode -ne 0) {
            throw "No se pudo clonar el repositorio destino (código $cloneExitCode)."
        }
    }

    if (-not (Test-Path -LiteralPath (Join-Path $script:RepoRoot '.git'))) {
        throw "La carpeta de sincronización existe pero no es un clon Git válido: '$script:RepoRoot'."
    }

    $repositoryRoot = & git -C $script:RepoRoot rev-parse --show-toplevel
    if ($LASTEXITCODE -ne 0) {
        throw 'No se pudo identificar la raíz del repositorio de sincronización.'
    }
    $repositoryRoot = [System.IO.Path]::GetFullPath(($repositoryRoot | Select-Object -First 1).Trim()).TrimEnd('\', '/')
    if (-not $repositoryRoot.Equals($script:RepoRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "La carpeta de sincronización no coincide con la raíz Git esperada: '$script:RepoRoot'."
    }

    $remoteUrl = & git -C $script:RepoRoot remote get-url origin
    if ($LASTEXITCODE -ne 0) {
        throw "El clon no tiene configurado el remoto 'origin'."
    }
    $actualRemote = (($remoteUrl | Select-Object -First 1).Trim() -replace '\.git$', '')
    $expectedRemote = $script:TargetRemote -replace '\.git$', ''
    if (-not $actualRemote.Equals($expectedRemote, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "El remoto 'origin' no es el repositorio esperado: '$actualRemote'."
    }

    $workingChanges = & git -C $script:RepoRoot status --porcelain --untracked-files=all
    if ($LASTEXITCODE -ne 0) {
        throw 'No se pudo revisar el estado del clon de sincronización.'
    }
    if (@($workingChanges).Count -gt 0) {
        throw "El clon de sincronización tiene cambios locales sin guardar: '$script:RepoRoot'."
    }

    $currentBranch = & git -C $script:RepoRoot branch --show-current
    if ($LASTEXITCODE -ne 0) {
        throw 'No se pudo consultar la rama del clon de sincronización.'
    }
    $currentBranch = ($currentBranch | Select-Object -First 1).Trim()
    if ($currentBranch -ne $script:TargetBranch) {
        Invoke-Git -Arguments @('switch', $script:TargetBranch)
    }

    Invoke-Git -Arguments @('fetch', 'origin', $script:TargetBranch)
    Invoke-Git -Arguments @('merge', '--ff-only', "origin/$($script:TargetBranch)")

    $divergence = & git -C $script:RepoRoot rev-list --left-right --count "origin/$($script:TargetBranch)...$($script:TargetBranch)"
    if ($LASTEXITCODE -ne 0) {
        throw 'No se pudo comprobar si hay commits pendientes de subir.'
    }
    $counts = (($divergence | Select-Object -First 1).Trim() -split '\s+')
    if ($counts.Count -ne 2) {
        throw 'Git devolvió un resultado inesperado al revisar los commits pendientes.'
    }
    if ([int]$counts[1] -gt 0) {
        Invoke-Git -Arguments @('push', 'origin', $script:TargetBranch)
    }
}

function Sync-ProjectFolder {
    Initialize-RemoteRepository

    $destinationPath = Join-Path $script:RepoRoot $script:FolderName
    $fullDestinationPath = [System.IO.Path]::GetFullPath($destinationPath)
    $repositoryPrefix = $script:RepoRoot + [System.IO.Path]::DirectorySeparatorChar
    if (-not $fullDestinationPath.StartsWith($repositoryPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw 'La carpeta destino quedó fuera del repositorio.'
    }

    if (Test-Path -LiteralPath (Join-Path $destinationPath '.git')) {
        throw "La carpeta destino contiene un repositorio anidado: '$destinationPath'."
    }
    New-Item -ItemType Directory -Path $destinationPath -Force | Out-Null

    Write-Host "Sincronizando '$script:FolderName' con '$script:TargetRemote' en '$script:TargetBranch'..."
    $robocopyArguments = @(
        $script:ProjectPath,
        $destinationPath,
        '/MIR',
        '/R:2',
        '/W:2',
        '/XD'
    ) + $script:ExcludedParts + @('/XF', '.git')

    & robocopy.exe @robocopyArguments
    $robocopyExitCode = $LASTEXITCODE
    if ($robocopyExitCode -ge 8) {
        throw "No se pudo sincronizar la carpeta del proyecto (Robocopy código $robocopyExitCode)."
    }

    Invoke-Git -Arguments @('--literal-pathspecs', 'add', '--all', '--', $script:FolderName)
    & git -C $script:RepoRoot diff --cached --quiet
    $diffExitCode = $LASTEXITCODE
    if ($diffExitCode -eq 1) {
        $message = 'Sync ' + $script:FolderName + ' ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
        Invoke-Git -Arguments @('commit', '-m', $message)
        Invoke-Git -Arguments @('push', 'origin', $script:TargetBranch)
        Write-Host "Cambios publicados en '$script:TargetBranch/$script:FolderName'."
    }
    elseif ($diffExitCode -eq 0) {
        Write-Host "La carpeta '$script:FolderName' ya estaba actualizada."
    }
    else {
        throw 'No se pudo comprobar si había cambios para publicar.'
    }
}

if ($Once) {
    Sync-ProjectFolder
    return
}

$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $script:ProjectPath
$watcher.Filter = '*'
$watcher.IncludeSubdirectories = $true
$watcher.NotifyFilter = [System.IO.NotifyFilters]::FileName -bor [System.IO.NotifyFilters]::DirectoryName -bor [System.IO.NotifyFilters]::LastWrite -bor [System.IO.NotifyFilters]::Size
$watcher.InternalBufferSize = 65536

$eventPrefix = 'AutoSubirRetos-' + [Guid]::NewGuid().ToString('N')
$sourceIds = @()
foreach ($eventName in @('Changed', 'Created', 'Deleted', 'Renamed', 'Error')) {
    $sourceId = "$eventPrefix-$eventName"
    Register-ObjectEvent -InputObject $watcher -EventName $eventName -SourceIdentifier $sourceId | Out-Null
    $sourceIds += $sourceId
}

$pendingChange = $false
$lastChange = $null
$watcher.EnableRaisingEvents = $true

try {
    Sync-ProjectFolder
    Write-Host "Vigilando '$script:ProjectPath'. Ctrl+C para detener."
    Write-Host 'Se excluyen .git, .vscode, .idea y node_modules. Los archivos borrados se eliminan de la carpeta sincronizada.'

    while ($true) {
        $eventRecord = Wait-Event -Timeout 1
        if ($eventRecord) {
            try {
                if ($eventRecord.SourceIdentifier -eq "$eventPrefix-Error") {
                    throw "El monitor de archivos falló: $($eventRecord.SourceEventArgs.GetException().Message)"
                }

                $eventArgs = $eventRecord.SourceEventArgs
                $changedPaths = @($eventArgs.FullPath)
                if ($eventArgs -is [System.IO.RenamedEventArgs]) {
                    $changedPaths += $eventArgs.OldFullPath
                }

                foreach ($changedPath in $changedPaths) {
                    $relativePath = Get-ProjectRelativePath -FullPath $changedPath
                    if ($relativePath -and -not (Test-ExcludedPath -RelativePath $relativePath)) {
                        $pendingChange = $true
                        $lastChange = Get-Date
                    }
                }
            }
            finally {
                Remove-Event -EventIdentifier $eventRecord.EventIdentifier -ErrorAction SilentlyContinue
            }
        }

        if ($pendingChange -and ((Get-Date) - $lastChange).TotalSeconds -ge $script:QuietSeconds) {
            Sync-ProjectFolder
            $pendingChange = $false
            $lastChange = $null
        }
    }
}
finally {
    $watcher.EnableRaisingEvents = $false
    $watcher.Dispose()
    foreach ($sourceId in $sourceIds) {
        Get-EventSubscriber |
            Where-Object { $_.SourceIdentifier -eq $sourceId } |
            Unregister-Event -ErrorAction SilentlyContinue
    }
}
