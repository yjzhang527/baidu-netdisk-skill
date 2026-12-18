$ErrorActionPreference='Stop'
$tmp=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$env:BAIDU_SKILL_CACHE=Join-Path $tmp 'cache with spaces'
$env:PANT_CONFIG_DIR=Join-Path $tmp 'config'
$env:Path="$env:SystemRoot\System32;$env:SystemRoot\System32\WindowsPowerShell\v1.0"
$pan=Join-Path $PSScriptRoot '..\skills\baidu-netdisk\scripts\pan.ps1'
foreach($run in 1,2){
  $out=& powershell.exe -NoProfile -File $pan install
  if($LASTEXITCODE -ne 0 -or "$out" -notmatch 'v5\.0\.1'){throw "Install $run failed"}
}
$bin=Get-ChildItem $tmp -Filter pant.exe -File -Recurse | Select-Object -First 1
[IO.File]::AppendAllText($bin.FullName,'x')
$ErrorActionPreference='Continue'
$result=& powershell.exe -NoProfile -File $pan install 2>&1
if($LASTEXITCODE -eq 0 -or "$result" -notmatch 'Invalid cached pant'){throw 'Integrity check failed'}
$ErrorActionPreference='Stop'
Remove-Item -LiteralPath $bin.FullName
Write-Output 'First install, reuse and tamper rejection passed.'
# The deliberately rejected binary left a nonzero native exit code.
exit 0
