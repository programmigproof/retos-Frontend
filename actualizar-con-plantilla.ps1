$ErrorActionPreference = 'Stop'

$project = $PSScriptRoot
$template = Join-Path $project (".proyecto-base-tailwind-" + [guid]::NewGuid().ToString('N'))

try {
    & git clone --depth 1 --branch main https://github.com/programmigproof/proyecto-base-tailwind.git $template
    if ($LASTEXITCODE -ne 0) {
        throw "No se pudo clonar la plantilla (codigo $LASTEXITCODE)."
    }

    Get-ChildItem -LiteralPath $template -Recurse -File |
        Where-Object { $_.FullName -notlike "$template\.git*" } |
        ForEach-Object {
            $relativePath = $_.FullName.Substring($template.Length).TrimStart('\', '/')
            $destination = Join-Path $project $relativePath

            if ($relativePath -ne 'package.json' -and -not (Test-Path -LiteralPath $destination)) {
                $destinationDirectory = Split-Path -Parent $destination
                if (-not (Test-Path -LiteralPath $destinationDirectory)) {
                    New-Item -ItemType Directory -Path $destinationDirectory -Force | Out-Null
                }
                Copy-Item -LiteralPath $_.FullName -Destination $destination
            }
        }

    $templatePackagePath = Join-Path $template 'package.json'
    $projectPackagePath = Join-Path $project 'package.json'

    if (-not (Test-Path -LiteralPath $projectPackagePath)) {
        Copy-Item -LiteralPath $templatePackagePath -Destination $projectPackagePath
    }
    else {
        $templatePackage = Get-Content -LiteralPath $templatePackagePath -Raw | ConvertFrom-Json
        $projectPackage = Get-Content -LiteralPath $projectPackagePath -Raw | ConvertFrom-Json

        foreach ($propertyName in @('scripts', 'dependencies', 'devDependencies')) {
            $templateProperty = $templatePackage.PSObject.Properties[$propertyName]
            $projectProperty = $projectPackage.PSObject.Properties[$propertyName]

            if ($null -eq $templateProperty) {
                continue
            }

            if ($null -eq $projectProperty) {
                Add-Member -InputObject $projectPackage -MemberType NoteProperty -Name $propertyName -Value $templateProperty.Value
                continue
            }

            foreach ($entry in $templateProperty.Value.PSObject.Properties) {
                $existingEntry = $projectProperty.Value.PSObject.Properties[$entry.Name]
                if ($null -eq $existingEntry) {
                    Add-Member -InputObject $projectProperty.Value -MemberType NoteProperty -Name $entry.Name -Value $entry.Value
                }
            }
        }

        $projectPackage |
            ConvertTo-Json -Depth 10 |
            Set-Content -LiteralPath $projectPackagePath -Encoding UTF8
    }
}
finally {
    if (Test-Path -LiteralPath $template) {
        Remove-Item -LiteralPath $template -Recurse -Force
    }
}

Push-Location -LiteralPath $project
try {
    & npm install
    if ($LASTEXITCODE -ne 0) {
        throw "npm install fallo (codigo $LASTEXITCODE)."
    }

    & npm run build
    if ($LASTEXITCODE -ne 0) {
        throw "npm run build fallo (codigo $LASTEXITCODE)."
    }
}
finally {
    Pop-Location
}
