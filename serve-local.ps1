$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath($PSScriptRoot).TrimEnd([System.IO.Path]::DirectorySeparatorChar)
$rootPrefix = $root + [System.IO.Path]::DirectorySeparatorChar
$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add('http://127.0.0.1:8000/')

$contentTypes = @{
  '.html' = 'text/html; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.js'   = 'text/javascript; charset=utf-8'
  '.json' = 'application/json; charset=utf-8'
  '.svg'  = 'image/svg+xml'
  '.png'  = 'image/png'
  '.ico'  = 'image/x-icon'
  '.webp' = 'image/webp'
}

try {
  $listener.Start()
} catch {
  Write-Host "Could not listen on http://127.0.0.1:8000/ : $($_.Exception.Message)" -ForegroundColor Red
  Write-Host 'Close another server using port 8000, then double-click Start-Coop-Ledger.cmd again.'
  exit 1
}

Write-Host 'Co-op Ledger is ready: http://127.0.0.1:8000/auth.html' -ForegroundColor Green
Write-Host "Serving folder: $root"
Write-Host 'This server listens only on this PC. Keep this window open; press Ctrl+C to stop.'

try {
  while ($listener.IsListening) {
    try { $context = $listener.GetContext() }
    catch { if ($listener.IsListening) { Write-Host $_.Exception.Message -ForegroundColor Red }; break }

    $response = $context.Response
    try {
      $response.Headers['Cache-Control'] = 'no-store'
      if ($context.Request.HttpMethod -notin @('GET', 'HEAD')) {
        $response.StatusCode = 405
        $bytes = [System.Text.Encoding]::UTF8.GetBytes('Method not allowed')
      } else {
        $requestPath = [System.Uri]::UnescapeDataString($context.Request.Url.AbsolutePath)
        if ([string]::IsNullOrWhiteSpace($requestPath) -or $requestPath -eq '/') { $requestPath = '/index.html' }
        $relativePath = $requestPath.TrimStart('/').Replace('/', [System.IO.Path]::DirectorySeparatorChar)
        $filePath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($root, $relativePath))

        if (-not $filePath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase) -and
            -not $filePath.Equals((Join-Path $root 'index.html'), [System.StringComparison]::OrdinalIgnoreCase)) {
          $response.StatusCode = 403
          $bytes = [System.Text.Encoding]::UTF8.GetBytes('Forbidden')
        } elseif (-not [System.IO.File]::Exists($filePath)) {
          $response.StatusCode = 404
          $bytes = [System.Text.Encoding]::UTF8.GetBytes('Not found')
        } else {
          $extension = [System.IO.Path]::GetExtension($filePath).ToLowerInvariant()
          if ($contentTypes.ContainsKey($extension)) { $response.ContentType = $contentTypes[$extension] }
          else { $response.ContentType = 'application/octet-stream' }
          $response.StatusCode = 200
          $bytes = [System.IO.File]::ReadAllBytes($filePath)
        }
      }

      $response.ContentLength64 = $bytes.LongLength
      if ($context.Request.HttpMethod -ne 'HEAD') { $response.OutputStream.Write($bytes, 0, $bytes.Length) }
    } catch {
      Write-Host "Request error: $($_.Exception.Message)" -ForegroundColor Yellow
      try { $response.StatusCode = 500 } catch {}
    } finally {
      Write-Host ("{0} {1} -> {2}" -f $context.Request.HttpMethod, $context.Request.Url.AbsolutePath, $response.StatusCode)
      $response.Close()
    }
  }
} finally {
  if ($listener.IsListening) { $listener.Stop() }
  $listener.Close()
}
