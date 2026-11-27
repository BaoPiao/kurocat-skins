$ErrorActionPreference = 'Stop'

function Read-SkinList($Path) {
    $json = [IO.File]::ReadAllText($Path)
    if (-not $json.TrimStart().StartsWith('[')) {
        throw "Expected a JSON array in $Path"
    }
    $skins = ConvertFrom-Json -InputObject $json
    foreach ($skin in $skins) {
        if ($skin -isnot [pscustomobject] -or $skin.id -isnot [string] -or
            $skin.name -isnot [string] -or $skin.furColor -isnot [string] -or
            $skin.eyeColorTop -isnot [string]) {
            throw "Invalid skin record in $Path"
        }
        $skin
    }
}

$temporaryPath = $null
try {
    $payloadPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'COCO.json'
    $payload = @(Read-SkinList $payloadPath)
    if ($payload.Count -ne 1 -or $payload[0].id -cne 'my-calico' -or $payload[0].name -cne 'COCO') {
        throw "Invalid COCO skin in $payloadPath"
    }

    $directory = Join-Path $env:APPDATA 'kuro-cat-pet'
    $target = Join-Path $directory 'cats.json'
    $existing = @()
    if ([IO.File]::Exists($target)) {
        $existing = @(Read-SkinList $target)
    }
    $updated = @($existing | Where-Object { $_.id -cne $payload[0].id }) + $payload
    $json = ConvertTo-Json -InputObject $updated -Depth 100

    [IO.Directory]::CreateDirectory($directory) | Out-Null
    $temporaryPath = Join-Path $directory ([Guid]::NewGuid().ToString() + '.tmp')
    [IO.File]::WriteAllText($temporaryPath, $json, [Text.UTF8Encoding]::new($false))
    if ([IO.File]::Exists($target)) {
        [IO.File]::Replace($temporaryPath, $target, [NullString]::Value)
    } else {
        [IO.File]::Move($temporaryPath, $target)
    }
    Write-Host 'COCO installed. Choose COCO from the KuroCat skin menu.'
} catch {
    [Console]::Error.WriteLine("COCO installation failed: " + $_.Exception.Message)
    exit 1
} finally {
    if ($temporaryPath -and [IO.File]::Exists($temporaryPath)) {
        [IO.File]::Delete($temporaryPath)
    }
}
