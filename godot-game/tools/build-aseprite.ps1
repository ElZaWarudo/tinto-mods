[CmdletBinding()]
param([string]$InstallPath = (Join-Path $env:USERPROFILE '.tinto\tools\aseprite'))

# Builds Aseprite from its official source for this machine and puts it on the
# user's PATH. It has no window: agents draw with it from the command line.
# Its licence allows a personal build and forbids sharing the program, so each
# machine compiles its own and nothing of it goes in a repository.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File build-aseprite.ps1
#
# Exit 0: ready, its path on the last line. Exit 2: the C++ tools are missing.

$ErrorActionPreference = 'Stop'
$version = '1.3.18.6'
$url = "https://github.com/aseprite/aseprite/releases/download/v$version/Aseprite-v$version-Source.zip"
$sha256 = 'fa9dd07a0c2a5ec91a4166333296bbb9e5c237933b59875d0cfee849d2358306'

$bin = Join-Path $InstallPath 'bin'
$exe = Join-Path $bin 'aseprite.exe'
$work = Join-Path $InstallPath "build-$version"
$zip = Join-Path $work 'source.zip'
$source = Join-Path $work 'source'
$build = Join-Path $work 'build'
$log = Join-Path $InstallPath 'build.log'

function Test-Aseprite([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $said = & $Path --version
    return $LASTEXITCODE -eq 0 -and [string]$said -match '^Aseprite\s+1\.'
}

function Add-ToUserPath([string]$Folder) {
    # Read unexpanded, so entries written as %NAME% stay that way.
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    try {
        $current = [string]$key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
        if (($current -split ';') -contains $Folder) { return }
        $key.SetValue('Path', (($current.TrimEnd(';'), $Folder) -ne '' -join ';'), 'ExpandString')
    } finally { $key.Close() }
    # Setting any variable this way tells the running programs to read them again.
    [Environment]::SetEnvironmentVariable('TINTO_PATH_CHANGED', $null, 'User')
}

if (Test-Aseprite $exe) {
    Add-ToUserPath $bin
    Write-Output "Aseprite is already built."
    Write-Output $exe
    exit 0
}

$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs = $null
if (Test-Path -LiteralPath $vswhere) {
    $vs = & $vswhere -all -sort -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath |
        Where-Object { Test-Path -LiteralPath (Join-Path $_ 'VC\Auxiliary\Build\vcvars64.bat') } | Select-Object -First 1
}
function Find-BuildTool([string]$Name, [string]$Bundled) {
    $found = Get-Command "$Name.exe" -ErrorAction SilentlyContinue
    if ($found) { return $found.Source }
    if ($vs) {
        $path = Join-Path $vs "Common7\IDE\CommonExtensions\Microsoft\CMake\$Bundled"
        if (Test-Path -LiteralPath $path -PathType Leaf) { return $path }
    }
}
$cmake = Find-BuildTool 'cmake' 'CMake\bin\cmake.exe'
$ninja = Find-BuildTool 'ninja' 'Ninja\ninja.exe'
if (-not ($vs -and $cmake -and $ninja)) {
    Write-Output 'The Visual Studio C++ tools (compiler, CMake and Ninja) are missing. This installs them and asks for an administrator:'
    Write-Output 'winget install --id Microsoft.VisualStudio.2022.BuildTools -e --accept-source-agreements --accept-package-agreements --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"'
    exit 2
}

New-Item -ItemType Directory -Path $work -Force | Out-Null
if (-not (Test-Path -LiteralPath $zip)) {
    Write-Output "Downloading the source of Aseprite $version..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $url -OutFile "$zip.partial" -UseBasicParsing
    Move-Item -LiteralPath "$zip.partial" -Destination $zip -Force
}
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $sha256) {
    throw "$zip is not the official source this script expects. Delete it and run this again."
}
if (-not (Test-Path -LiteralPath (Join-Path $work 'extracted'))) {
    New-Item -ItemType Directory -Path $source -Force | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf $zip -C $source
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $source 'CMakeLists.txt'))) {
        throw 'Could not extract the source.'
    }
    New-Item -ItemType File -Path (Join-Path $work 'extracted') | Out-Null
}

# No window, scripting on; network and optional codecs off.
$flags = @(
    '-G Ninja', "-DCMAKE_MAKE_PROGRAM=`"$($ninja.Replace('\', '/'))`"", '-DCMAKE_BUILD_TYPE=Release',
    '-DLAF_BACKEND=none', '-DLAF_WITH_CLIP=ON', '-DLAF_WITH_EXAMPLES=OFF', '-DENABLE_SCRIPTING=ON',
    '-DENABLE_NEWS=OFF', '-DENABLE_UPDATER=OFF', '-DENABLE_WEBSOCKET=OFF', '-DENABLE_TESTS=OFF',
    '-DCMAKE_NINJA_CMCLDEPS_RC=OFF', '-DENABLE_CCACHE=OFF', '-DFT_DISABLE_BZIP2=ON', '-DENABLE_BZip2=OFF',
    '-DENABLE_OPENSSL=OFF', '-DENABLE_LZMA=OFF', '-DENABLE_ZSTD=OFF', '-DENABLE_LZ4=OFF',
    '-DENABLE_LIBXML2=OFF', '-DENABLE_EXPAT=OFF'
)
# Strawberry Perl ships its own zlib and libpng: keep them out of this build.
if (Test-Path -LiteralPath 'C:/Strawberry/c') { $flags += '-DCMAKE_IGNORE_PREFIX_PATH=C:/Strawberry/c' }
# Two processors stay free for whatever the user is doing.
$jobs = [Math]::Max(1, [Environment]::ProcessorCount - 2)
$script = Join-Path $work 'build.cmd'
$lines = @(
    '@echo off',
    'chcp 65001 >nul',
    'set VSLANG=1033',
    "call `"$(Join-Path $vs 'VC\Auxiliary\Build\vcvars64.bat')`"",
    'if errorlevel 1 exit /b 1',
    "`"$cmake`" -S `"$source`" -B `"$build`" $($flags -join ' ')",
    'if errorlevel 1 exit /b 1',
    "`"$cmake`" --build `"$build`" --target aseprite --parallel $jobs",
    'exit /b %errorlevel%'
)
[System.IO.File]::WriteAllText($script, ($lines -join "`r`n"), [System.Text.UTF8Encoding]::new($false))

Write-Output "Building Aseprite $version. It usually takes 10 to 40 minutes. Log: $log"
$process = Start-Process -FilePath 'cmd.exe' -ArgumentList '/d', '/c', "`"$script`"" -NoNewWindow -Wait -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
if ($process.ExitCode -ne 0) { throw "The build failed (exit $($process.ExitCode)). See $log and $log.err." }
if (-not (Test-Aseprite (Join-Path $build 'bin\aseprite.exe'))) { throw "The program built does not start. See $log." }

# Only the program stays; its source and build files take gigabytes.
Copy-Item -LiteralPath (Join-Path $build 'bin') -Destination $InstallPath -Recurse -Force
Remove-Item -LiteralPath $work -Recurse -Force
Add-ToUserPath $bin
Write-Output "Built $(& $exe --version)."
Write-Output $exe
