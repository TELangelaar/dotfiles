# Cache the output of slow init commands (oh-my-posh, uv) and dot-source it.
# The cache is regenerated when the tool's exe (or the theme) is newer than the cache.
$InitCacheDir = Join-Path $env:LOCALAPPDATA 'pwsh-init-cache'
function Import-CachedInit {
  param([string] $Name, [scriptblock] $Generate, [string[]] $DependsOn)
  $cmd = Get-Command $Name -ErrorAction SilentlyContinue
  if (-not $cmd) { return }
  $cache = Join-Path $InitCacheDir "$Name.ps1"
  $stale = -not (Test-Path $cache)
  if (-not $stale) {
    $cacheTime = (Get-Item $cache).LastWriteTimeUtc
    foreach ($dep in @($cmd.Source) + $DependsOn) {
      if ($dep -and (Test-Path $dep) -and (Get-Item $dep -Force).LastWriteTimeUtc -gt $cacheTime) { $stale = $true; break }
    }
  }
  if ($stale) {
    New-Item -ItemType Directory -Force $InitCacheDir | Out-Null
    (& $Generate) | Out-String | Set-Content -Path $cache -Encoding utf8
  }
  . $cache
}

$OmpTheme = "$($HOME)\.config\oh-my-posh\theme.omp.json"
Import-CachedInit -Name oh-my-posh -DependsOn $OmpTheme -Generate { oh-my-posh init pwsh --config $OmpTheme }

# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
# Be aware that if you are missing these lines from your profile, tab completion
# for `choco` will not function.
# See https://ch0.co/tab-completion for details.
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
  Import-Module "$ChocolateyProfile"
}

# Functions

function co
{
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [ArgumentCompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)

            $branchList = (git branch --format='%(refname:short)')

            if ([string]::IsNullOrWhiteSpace($wordToComplete)) {
                return $branchList;
            }

            $branchList | Select-String "$wordToComplete"
        })]
        [string] $branch
    )

    git checkout $branch;
}

function cor
{
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [ArgumentCompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)

            $branchList = (git branch -r --format='%(refname:short)')

            if ([string]::IsNullOrWhiteSpace($wordToComplete)) {
                return $branchList;
            }

            $branchList | Select-String "$wordToComplete"
        })]
        [string] $branch
    )

    git checkout $branch.Substring(7); # $branch = origin/feature/xx, substring removes origin/ 
}

function dbl 
{
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [ArgumentCompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)

            $branchList = (git branch --format='%(refname:short)')

            if ([string]::IsNullOrWhiteSpace($wordToComplete)) {
                return $branchList;
            }

            $branchList | Select-String "$wordToComplete"
        })]
        [string] $branch
    )

    git branch -D $branch;
}

function dbla {
    $branchList = git branch --format='%(refname:short)'

    foreach ($branch in $branchList) {
        if ($branch -notcontains 'master') {
            Write-Output $branch
            git branch -D $branch;
        }
    }
}

function runcy {
    param(
        [Parameter(Mandatory)]
        [ArgumentCompleter({
            param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)

            $e2eTestsList = Get-ChildItem -Path ".\apps\client-e2e\src\e2e\" -Recurse -Filter *.cy.ts
            
            if ([string]::IsNullOrWhiteSpace($wordToComplete)) {
                return $e2eTestsList.Name;
            }

            $e2eTestsList.Name | Select-String "$wordToComplete"
        })]
        [string] $cyTests
    )
    npx nx run client-e2e:e2e --base-url https://localhost:4200 --env.RUN_ID=1 --spec "**\*$($cyTests)"
}

function gs {
  git status
}

Import-CachedInit -Name uv -Generate { uv generate-shell-completion powershell }

# Machine-specific settings (not in the dotfiles repo)
$LocalProfile = "$($HOME)\.config\powershell\profile.local.ps1"
if (Test-Path $LocalProfile) {
  . $LocalProfile
}
