param(
    [string]$Owner = "sireoh",
    [string]$Repo = "vincef",
    [ValidateSet("patch", "minor", "major", "none")]
    [string]$Bump = "patch"
)

$ErrorActionPreference = "Stop"

$Root = $PSScriptRoot
$VersionFile = Join-Path $Root "VERSION"
$Dockerfile = Join-Path $Root "Dockerfile"
$PackageFile = Join-Path $Root "package.json"
$Dist = Join-Path $Root "dist"

foreach ($path in @($Dockerfile, $PackageFile, $VersionFile)) {
    if (-not (Test-Path $path -PathType Leaf)) {
        throw "Required file not found: $path"
    }
}

$answer = Read-Host "Run 'npm run build' before building the image? [y/N]"
if ($answer -match '^(?i:y(es)?)$') {
    Write-Host "==> Building frontend..." -ForegroundColor Cyan
    npm run build --prefix $Root
    if ($LASTEXITCODE -ne 0) { throw "Frontend build failed (npm run build)" }
    Write-Host "==> Frontend build completed." -ForegroundColor Green
} else {
    Write-Host "==> Skipping frontend build." -ForegroundColor Yellow
}

if (-not (Test-Path $Dist -PathType Container)) {
    throw "Build output not found at $Dist. Run 'npm run build' or choose yes at the prompt."
}

$current = (Get-Content $VersionFile -Raw).Trim()
if ($current -notmatch '^(\d+)\.(\d+)\.(\d+)$') {
    throw "VERSION must be X.Y.Z (got: '$current')"
}

$major = [int]$Matches[1]
$minor = [int]$Matches[2]
$patch = [int]$Matches[3]

switch ($Bump) {
    "major" { $major++; $minor = 0; $patch = 0 }
    "minor" { $minor++; $patch = 0 }
    "patch" { $patch++ }
}

$Version = "$major.$minor.$patch"
$Image = "ghcr.io/${Owner}/${Repo}"
$TaggedImage = "${Image}:$Version"
$FloatingImage = "${Image}:latest"

Write-Host "Version: $current -> $Version" -ForegroundColor Yellow
Write-Host "==> Building $TaggedImage" -ForegroundColor Cyan
docker build -f $Dockerfile -t $TaggedImage $Root
if ($LASTEXITCODE -ne 0) { throw "Docker build failed" }

Write-Host "==> Pushing $TaggedImage" -ForegroundColor Cyan
docker push $TaggedImage
if ($LASTEXITCODE -ne 0) { throw "Docker push failed for $TaggedImage" }

Write-Host "==> Tagging and pushing $FloatingImage" -ForegroundColor Cyan
docker tag $TaggedImage $FloatingImage
if ($LASTEXITCODE -ne 0) { throw "Docker tag failed for $FloatingImage" }
docker push $FloatingImage
if ($LASTEXITCODE -ne 0) { throw "Docker push failed for $FloatingImage" }

Set-Content -Path $VersionFile -Value $Version -NoNewline -Encoding ascii

Write-Host "`nDone. Pushed:" -ForegroundColor Green
Write-Host "  $TaggedImage"
Write-Host "  $FloatingImage"