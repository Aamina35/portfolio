$root = 'C:\Users\DELL\Desktop\my-portfolio'
$prefix = 'http://localhost:8000/'
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
try {
    $listener.Start()
    Write-Output "Listening on http://localhost:8000/"
    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        $req = $ctx.Request
        $path = $req.Url.AbsolutePath.TrimStart('/')
        if ($path -eq '') { $path = 'index.html' }
        $file = Join-Path $root $path
        if (-not (Test-Path $file)) {
            $respStr = "404 Not Found"
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($respStr)
            $ctx.Response.StatusCode = 404
            $ctx.Response.ContentType = 'text/plain'
            $ctx.Response.ContentLength64 = $buffer.Length
            $ctx.Response.OutputStream.Write($buffer,0,$buffer.Length)
            $ctx.Response.Close()
            continue
        }
        $bytes = [System.IO.File]::ReadAllBytes($file)
        $ctx.Response.ContentLength64 = $bytes.Length
        switch -Regex ($file) {
            '\.html$' { $ctx.Response.ContentType = 'text/html' }
            '\.css$' { $ctx.Response.ContentType = 'text/css' }
            '\.js$' { $ctx.Response.ContentType = 'application/javascript' }
            '\.png$' { $ctx.Response.ContentType = 'image/png' }
            '\.jpe?g$' { $ctx.Response.ContentType = 'image/jpeg' }
            '\.pdf$' { $ctx.Response.ContentType = 'application/pdf' }
            default { $ctx.Response.ContentType = 'application/octet-stream' }
        }
        $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length)
        $ctx.Response.Close()
    }
} finally {
    $listener.Stop()
    $listener.Close()
}