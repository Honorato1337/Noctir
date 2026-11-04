# Fetch only the Windows release entry from the official multi-platform ZIP.
# HTTPS byte ranges avoid downloading 1.2 GB of unrelated platform templates.
$ErrorActionPreference = 'Stop'
$templateUrl = 'https://godot-releases.nbg1.your-objectstorage.com/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz'
$outputDirectory = Join-Path $PSScriptRoot '../.godot/export-tools/templates'
[void][IO.Directory]::CreateDirectory($outputDirectory)
$httpClient = [Net.Http.HttpClient]::new()
$httpClient.Timeout = [TimeSpan]::FromMinutes(3)
function Read-RemoteRange([long]$first, [long]$last) {
    $request = [Net.Http.HttpRequestMessage]::new([Net.Http.HttpMethod]::Get, ($templateUrl + "?windows_range=$first-$last"))
    $request.Headers.Range = [Net.Http.Headers.RangeHeaderValue]::new($first,$last)
    $response = $httpClient.SendAsync($request).GetAwaiter().GetResult()
    try {
        if ([int]$response.StatusCode -ne 206) { throw "Server did not honor byte range: $($response.StatusCode)" }
        $bytes = $response.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
        if ($bytes.LongLength -ne $last-$first+1) { throw 'Incomplete byte range' }
        return ,$bytes
    } finally { $response.Dispose(); $request.Dispose() }
}
try {
    $head = [Net.Http.HttpRequestMessage]::new([Net.Http.HttpMethod]::Head,$templateUrl)
    $response = $httpClient.SendAsync($head).GetAwaiter().GetResult()
    [void]$response.EnsureSuccessStatusCode()
    $size = [long]$response.Content.Headers.ContentLength
    $response.Dispose(); $head.Dispose()
    $tail = Read-RemoteRange ($size-65557) ($size-1)
    $end = -1
    for ($index=$tail.Length-22; $index -ge 0; $index--) {
        if ([BitConverter]::ToUInt32($tail,$index) -eq 0x06054b50) { $end=$index; break }
    }
    if ($end -lt 0) { throw 'ZIP directory footer missing' }
    $directorySize = [BitConverter]::ToUInt32($tail,$end+12)
    $directoryOffset = [BitConverter]::ToUInt32($tail,$end+16)
    $directory = Read-RemoteRange $directoryOffset ($directoryOffset+$directorySize-1)
    $offset = 0
    $found = $false
    while ($offset+46 -le $directory.Length) {
        if ([BitConverter]::ToUInt32($directory,$offset) -ne 0x02014b50) { throw 'Invalid ZIP directory entry' }
        $method = [BitConverter]::ToUInt16($directory,$offset+10)
        $compressed = [BitConverter]::ToUInt32($directory,$offset+20)
        $uncompressed = [BitConverter]::ToUInt32($directory,$offset+24)
        $nameSize = [BitConverter]::ToUInt16($directory,$offset+28)
        $extraSize = [BitConverter]::ToUInt16($directory,$offset+30)
        $commentSize = [BitConverter]::ToUInt16($directory,$offset+32)
        $localOffset = [BitConverter]::ToUInt32($directory,$offset+42)
        $name = [Text.Encoding]::UTF8.GetString($directory,$offset+46,$nameSize)
        if ($name -eq 'templates/windows_release_x86_64.exe') {
            $header = Read-RemoteRange $localOffset ($localOffset+29)
            if ([BitConverter]::ToUInt32($header,0) -ne 0x04034b50 -or $method -ne 8) { throw 'Unexpected Windows template format' }
            $dataOffset = $localOffset+30+[BitConverter]::ToUInt16($header,26)+[BitConverter]::ToUInt16($header,28)
            Write-Output "Downloading Windows template: $compressed compressed bytes"
            $data = Read-RemoteRange $dataOffset ($dataOffset+$compressed-1)
            $memory = [IO.MemoryStream]::new($data,$false)
            $deflate = [IO.Compression.DeflateStream]::new($memory,[IO.Compression.CompressionMode]::Decompress)
            $destination = Join-Path $outputDirectory 'windows_release_x86_64.exe'
            $file = [IO.File]::Create($destination)
            try { $deflate.CopyTo($file) } finally { $file.Dispose(); $deflate.Dispose(); $memory.Dispose() }
            if ((Get-Item -LiteralPath $destination).Length -ne $uncompressed) { throw 'Uncompressed template size mismatch' }
            Get-FileHash -LiteralPath $destination -Algorithm SHA256 | Format-List
            $found = $true
            break
        }
        $offset += 46+$nameSize+$extraSize+$commentSize
    }
    if (-not $found) { throw 'Windows release template missing from official ZIP' }
} finally { $httpClient.Dispose() }
