@echo off
title Mumbai Proxy  -  SOCKS 127.0.0.1:1080
echo ============================================================
echo   Personal proxy tunnel
echo   A SOCKS5 proxy will be available at 127.0.0.1 port 1080.
echo   Keep this window open (minimized is fine) for the proxy.
echo   Close this window, or press Ctrl+C, to turn it OFF.
echo ============================================================
echo.

:loop
echo [%time%] Connecting to 80.225.245.117 ...
ssh -N -D 1080 -i "%USERPROFILE%\.ssh\id_ed25519" -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes -o StrictHostKeyChecking=accept-new opc@80.225.245.117
echo.
echo [%time%] Disconnected. Reconnecting in 5 seconds... (close this window to stop)
timeout /t 5 /nobreak >nul
goto loop
