#!/usr/bin/env bash
set -euo pipefail
umask 077
export WINEPREFIX="${TFLEX_PREFIX:-$HOME/Games/tflex-cad17}"
export PROTONPATH="${TFLEX_PROTON_PATH:-$HOME/.steam/steam/compatibilitytools.d/GE-Proton11-17-x86_64}"
locale_archive="$HOME/.local/share/tflex17/locales/lib/locale/locale-archive"
if [[ -r "$locale_archive" ]]; then
    target_locale="${TFLEX_LOCALE:-ru_RU.UTF-8}"
    if [[ "${LOCALE_ARCHIVE_2_27:-}" != "$locale_archive" || "${LC_ALL:-}" != "$target_locale" || "${LANG:-}" != "$target_locale" || "${HOST_LC_ALL:-}" != "$target_locale" ]]; then
        exec env LOCALE_ARCHIVE="$locale_archive" LOCALE_ARCHIVE_2_27="$locale_archive" LANG="$target_locale" LC_ALL="$target_locale" HOST_LC_ALL="$target_locale" bash "$0" "$@"
    fi
fi
export GAMEID=tflex-cad17
export PROTON_USE_WINED3D=1
export PROTON_ENABLE_WAYLAND=0
export PROTON_USE_WAYLAND=0
export PROTONFIXES_DISABLE=1
export PROTON_USE_XALIA=0
export UMU_RUNTIME_UPDATE=0
export WINEDEBUG=-all
export UMU_LOG=1
export WINETRICKS_CACHE="$WINEPREFIX/setup-cache"
export WINEDLLOVERRIDES='winemenubuilder.exe=d'
sources="$WINEPREFIX/setup-sources"
components="$sources/Components"
logs="$WINEPREFIX/setup-logs"
mkdir -p "$logs" "$WINETRICKS_CACHE"
mkdir -p "$sources"
chmod u+x "$PROTONPATH/protonfixes/winetricks" "$PROTONPATH"/protonfixes/files/bin/*
cp -rn "$sources/winetricks/." "$WINETRICKS_CACHE/"
if [[ ! -f "$WINEPREFIX/system.reg" ]]; then
    umu-run wineboot -u >"$logs/prefix-init.log" 2>&1
fi
# .NET installers replace Wine's builtin CLR libraries. Materialize links so
# the installer writes inside this prefix instead of into the mounted runner.
python3 - <<'PY'
from pathlib import Path
import os, shutil
root = Path(os.environ['WINEPREFIX']) / 'drive_c/windows'
runner = Path(os.environ['PROTONPATH']).resolve()
copied = 0
for path in root.rglob('*'):
    if not path.is_symlink() or not path.resolve().is_relative_to(runner):
        continue
    if not path.exists():
        path.unlink()
    elif path.is_file():
        temporary = path.with_name(path.name + '.tflex-copy')
        shutil.copyfile(path, temporary)
        temporary.chmod(0o644)
        temporary.replace(path)
        copied += 1
print('Materialized builtin files:', copied)
PY
run_step() {
    local step="$1"
    shift
    if [[ -f "$logs/$step.done" ]]; then
        printf 'Already completed: %s\n' "$step"
        return
    fi
    printf 'Installing: %s\n' "$step"
    if "$@" >"$logs/$step.log" 2>&1; then
        touch "$logs/$step.done"
        printf 'Completed: %s\n' "$step"
    else
        local status=$?
        if [[ "$status" == 194 ]]; then
            touch "$logs/$step.done"
            printf 'Completed (reboot requested): %s\n' "$step"
            return
        fi
        tail -n 50 "$logs/$step.log"
        return "$status"
    fi
}
if [[ ! -f "$logs/dotnet48-win7.done" ]]; then
    run_step remove-mono umu-run winetricks remove_mono
fi
run_step dotnet-win7 umu-run winetricks win7
run_step dotnet48-win7 env WINEDLLOVERRIDES='fusion=b;winemenubuilder.exe=d' WINEDEBUG=err+all,warn+msi umu-run "$WINETRICKS_CACHE/dotnet48/ndp48-x86-x64-allos-enu.exe" /q /norestart
run_step dotnet-verify umu-run reg query 'HKLM\Software\Microsoft\NET Framework Setup\NDP\v4\Full' /v Release
run_step restore-win10 umu-run winetricks win10
run_step dotnet-native umu-run reg add 'HKCU\Software\Wine\DllOverrides' /v mscoree /t REG_SZ /d native /f
run_step vcrun2019 umu-run winetricks vcrun2019
run_step d3dcompiler47 umu-run winetricks d3dcompiler_47
run_step fonts umu-run winetricks corefonts fontsmooth=rgb
run_step access umu-run "$components/AccessDatabaseEngine.exe" /quiet /norestart
run_step tsc umu-run msiexec /i "$components/Setup_TSC2.msi" /qn /norestart /L*v 'C:\tsc-install.log'
run_step hasp-reg umu-run regedit /S "$components/fake_hasp.reg"
run_step cad umu-run msiexec /i "$sources/T-FLEX CAD 17/T-FLEX CAD 17.msi" /qn /norestart /L*v 'C:\tflex-cad17-install.log'
run_step docs umu-run msiexec /i "$sources/T-FLEX DOCs 17/T-FLEX DOCs 17.msi" /qn /norestart /L*v 'C:\tflex-docs17-install.log'
printf 'Finished installing CAD and DOCs.\n'
