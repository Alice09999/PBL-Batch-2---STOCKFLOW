param(
  [string]$BaseUrl = "http://127.0.0.1:8000",
  [int]$Requests = 50
)

Write-Host "Running simple load test ($Requests requests) against $BaseUrl/api/health ..."
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$ok = 0
for ($i = 1; $i -le $Requests; $i++) {
  try {
    $res = Invoke-WebRequest -Uri "$BaseUrl/api/health" -UseBasicParsing -TimeoutSec 5
    if ($res.StatusCode -eq 200) { $ok++ }
  } catch { }
}
$sw.Stop()
Write-Host ("Completed: {0}/{1} OK in {2:N2} ms (avg {3:N2} ms/req)" -f $ok, $Requests, $sw.Elapsed.TotalMilliseconds, ($sw.Elapsed.TotalMilliseconds / $Requests))
