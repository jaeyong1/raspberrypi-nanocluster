@echo off
setlocal
title NanoCluster - Live TFTP and NFS Monitor v2
powershell.exe -NoLogo -NoProfile -Command "$ErrorActionPreference = 'Continue'; Write-Host '[TFTP] UDP 69, 50000-50010' -ForegroundColor Cyan; Write-Host '[NFS ] TCP/UDP 111, 2049, 20048' -ForegroundColor Yellow; Write-Host 'All nodes | eth0 | 192.168.0.17 | Live only, no file | Ctrl+C to stop'; & wsl.exe -d Ubuntu -u root --exec tcpdump -i eth0 -nn -l -q 'ip and host 192.168.0.17 and ((udp and (port 69 or portrange 50000-50010)) or ((tcp or udp) and (port 111 or port 2049 or port 20048)))' | ForEach-Object { $line = [string]$_; if ($line -match '(?<![0-9.])192\.168\.0\.17\.(69|5000[0-9]|50010)(?=\s|:)') { $tag='[TFTP] '; $color='Cyan' } elseif ($line -match '(?<![0-9.])192\.168\.0\.17\.(111|2049|20048)(?=\s|:)') { $tag='[NFS ] '; $color='Yellow' } else { $tag='[OTHER] '; $color='Gray' }; $previous=[Console]::ForegroundColor; try { [Console]::ForegroundColor=$color; [Console]::Write(([string][char]13 + $tag + $line.TrimEnd([char[]]@([char]13,[char]10)) + [char]13 + [char]10)) } finally { [Console]::ForegroundColor=$previous } }; exit $LASTEXITCODE"
if errorlevel 1 (
    echo.
    echo Capture ended with an error. Check WSL, eth0 and tcpdump.
    pause
)
endlocal
