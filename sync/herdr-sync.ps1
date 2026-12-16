# Keeps these mods identical across machines.
# 1. copy each mod from ~/.config/herdr-app/mods into the repo (the live copy is the one you edit),
# 2. commit, pull --rebase, push,
# 3. copy the result back, so herdr hot-reloads what came from the other machine.
# On a conflict it stops and writes sync\last-error.log.
# sync\applied lists the mods whose live copy came from the repo. A live folder that is not listed
# may be older than the repo's: the repo wins and the live one is saved in sync\backup\.
Set-Location (Split-Path -Parent $PSScriptRoot)
$mods = Join-Path ($(if ($env:HERDR_APP_HOME) { $env:HERDR_APP_HOME } else { "$HOME\.config\herdr-app" })) "mods"
$pairs = @{ "workbench" = "code"; "agents-by-repo" = "my-agents"; "files-to-editor" = "my-files"; "spaces-pinned" = "my-spaces" }
$log = "sync\last-error.log"
$skip = @("/XF", "gpui-kit.d.ts", "jsconfig.json", "/NFL", "/NDL", "/NJH", "/NJS", "/NP")
$out = (git fetch -q 2>&1 | ForEach-Object { "$_" }) -join "`n"
if ($LASTEXITCODE -ne 0) { "$(Get-Date) fetch failed`n$out" | Out-File -Encoding utf8 $log; exit 1 }
$applied = @(Get-Content "sync\applied" -ErrorAction SilentlyContinue)
foreach ($k in $pairs.Keys) {
  $mod = $pairs[$k]
  $live = Join-Path $mods $mod
  if (-not (Test-Path $live)) { continue }
  git cat-file -e "@{u}:$k/mods/$mod" 2>$null
  $inRepo = $LASTEXITCODE -eq 0
  $target = if ($applied -contains $mod -or -not $inRepo) { "$k\mods\$mod" } else { "sync\backup\$mod" }
  robocopy $live $target /MIR @skip | Out-Null
}
git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) { git commit -q -m "sync: windows" }
$out = (git pull -q --rebase --autostash 2>&1 | ForEach-Object { "$_" }) -join "`n"
if ($LASTEXITCODE -ne 0) {
  git rebase --abort 2>$null
  "$(Get-Date) pull failed`n$out" | Out-File -Encoding utf8 $log; exit 1
}
foreach ($k in $pairs.Keys) { robocopy "$k\mods\$($pairs[$k])" (Join-Path $mods $pairs[$k]) /E @skip | Out-Null }
$pairs.Keys | Where-Object { Test-Path "$_\mods\$($pairs[$_])" } | ForEach-Object { $pairs[$_] } | Set-Content "sync\applied"
$out = (git push -q 2>&1 | ForEach-Object { "$_" }) -join "`n"
if ($LASTEXITCODE -ne 0) { "$(Get-Date) push failed`n$out" | Out-File -Encoding utf8 $log; exit 1 }
Remove-Item $log -ErrorAction SilentlyContinue
exit 0
