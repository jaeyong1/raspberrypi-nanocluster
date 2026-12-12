@echo off
setlocal
title NanoCluster - WSL Server
echo Starting Ubuntu and checking NanoCluster services...
echo Waiting for TFTP, NFS and the expected LAN address.
echo.
wsl.exe -d Ubuntu --exec /bin/bash -c "for i in {1..30}; do if systemctl is-active --quiet cm5-tftp.service && systemctl is-active --quiet nfs-server.service && ip -4 -o addr show dev eth0 | grep -Fq ' 192.168.0.17/'; then echo '[OK] TFTP and NFS are active. Server IP: 192.168.0.17'; echo '[READY] You can power on the NanoCluster.'; echo 'Keep this window open until all nodes have shut down.'; exec /usr/bin/sleep infinity; fi; sleep 1; done; echo '[ERROR] Server not ready. Do not power on the nodes yet.'; ip -br -4 addr; systemctl is-active cm5-tftp.service nfs-server.service; exit 1"
if errorlevel 1 (
    echo.
    echo WSL command ended or readiness check failed.
    echo Check Ubuntu before using the cluster.
    pause
)
endlocal
