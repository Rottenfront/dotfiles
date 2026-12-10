#!/usr/bin/env bash
set -euo pipefail
launcher="$HOME/.local/bin/tflex17"
"$launcher" run reg add 'HKLM\Software\Microsoft\.NETFramework' /v InstallRoot /t REG_SZ /d 'C:\windows\Microsoft.NET\Framework64\' /f /reg:64
"$launcher" run reg add 'HKLM\Software\Microsoft\.NETFramework' /v InstallRoot /t REG_SZ /d 'C:\windows\Microsoft.NET\Framework\' /f /reg:32
"$launcher" run reg add 'HKCU\Software\Wine\DllOverrides' /v mscoree /t REG_SZ /d native /f
