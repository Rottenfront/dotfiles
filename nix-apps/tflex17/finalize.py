from pathlib import Path
import os
import shutil
import sqlite3
import subprocess
import time
import sys

home = Path.home()
prefix = Path(os.environ.get('TFLEX_PREFIX', home / 'Games/tflex-cad17'))
script_dir = Path(__file__).resolve().parent
data = home / '.local/share/tflex17'
lm_src = prefix / 'setup-sources/HASP_Linux'
lm = data / 'license-manager'
state = data / 'license-state'
for path in [lm, state, home / '.local/bin', home / '.config/systemd/user', home / '.local/share/applications']:
    path.mkdir(parents=True, exist_ok=True)
if not (lm / 'hasplmd_x86_64').exists():
    shutil.copyfile(lm_src / 'aksusbd/bin/hasplmd_x86_64', lm / 'hasplmd_x86_64')
(lm / 'hasplmd_x86_64').chmod(0o755)
for source in lm_src.glob('*.so'):
    if not (state / source.name).exists():
        shutil.copyfile(source, state / source.name)
(state / 'templates').mkdir(exist_ok=True)
for source in (lm_src / 'aksusbd/bin').glob('*.alp'):
    shutil.copyfile(source, state / 'templates' / source.name)
ini = state / 'hasplm.ini'
if not ini.exists():
    ini.write_text('[SERVER]\nACCremote = 0\naccessfromremote = 0\naccesstoremote = 1\n\n[REMOTE]\nbroadcastsearch = 0\n')
unit = home / '.config/systemd/user/tflex-license-manager.service'
unit.write_text(f'''[Unit]
Description=T-FLEX Sentinel License Manager
After=network.target

[Service]
Type=simple
Environment=HASPLM_PREFIX={state}
WorkingDirectory={state}
ExecStart=/run/current-system/sw/bin/steam-run {lm}/hasplmd_x86_64 -f
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
''')
shutil.copyfile(script_dir / 'tflex17', home / '.local/bin/tflex17')
(home / '.local/bin/tflex17').chmod(0o755)
if '--license-only' in sys.argv:
    subprocess.run(['systemctl', '--user', 'daemon-reload'], check=True)
    subprocess.run(['systemctl', '--user', 'enable', '--now', 'tflex-license-manager.service'], check=True)
    print('Started local license manager.')
    sys.exit(0)
apps = [
    ('cad', 'T-FLEX CAD 17', prefix / 'drive_c/Program Files/T-FLEX CAD 17/Program/TFlexCad.exe'),
    ('docs', 'T-FLEX DOCs 17', prefix / 'drive_c/Program Files (x86)/T-FLEX DOCs 17/Program/TFlex.DOCs.Client.exe'),
]
lutris = home / '.local/share/lutris'
db_path = lutris / 'pga.db'
config_dir = lutris / 'games'
config_dir.mkdir(parents=True, exist_ok=True)
db = sqlite3.connect(db_path)
backup_path = data / 'lutris-before-tflex17.db'
if not backup_path.exists():
    with sqlite3.connect(backup_path) as backup:
        db.backup(backup)
for kind, name, exe in apps:
    if not exe.exists():
        raise RuntimeError(f'Installation is missing: {exe}')
    slug = f'tflex-{kind}-17'
    config = f'''game:
  arch: win64
  exe: {exe}
  prefix: {prefix}
wine:
  version: GE-Proton11-17
  dxvk: false
  vkd3d: false
  esync: true
  fsync: true
system:
  env:
    GAMEID: tflex-cad17
    PROTONFIXES_DISABLE: "1"
    PROTON_USE_XALIA: "0"
    PROTON_ENABLE_WAYLAND: "0"
    PROTON_USE_WAYLAND: "0"
    MESA_GL_VERSION_OVERRIDE: "3.3"
    MESA_GLSL_VERSION_OVERRIDE: "330"
    LANG: ru_RU.UTF-8
    LC_ALL: ru_RU.UTF-8
    HOST_LC_ALL: ru_RU.UTF-8
    LOCALE_ARCHIVE: {data}/locales/lib/locale/locale-archive
    LOCALE_ARCHIVE_2_27: {data}/locales/lib/locale/locale-archive
'''
    config_file = config_dir / f'{slug}.yml'
    if config_file.exists() and config_file.read_text() != config:
        shutil.copyfile(config_file, data / f'{slug}-before.yml')
    config_file.write_text(config)
    if not db.execute('SELECT id FROM games WHERE slug=?', (slug,)).fetchone():
        db.execute('INSERT INTO games (name, sortname, slug, platform, runner, executable, directory, installed, installed_at, configpath) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                   (name, name.lower(), slug, 'Windows', 'wine', str(exe), str(prefix), 1, int(time.time()), slug))
    (home / '.local/share/applications' / f'{slug}.desktop').write_text(f'''[Desktop Entry]
Type=Application
Name={name}
Exec={home}/.local/bin/tflex17 {kind} %F
Icon=applications-engineering
Categories=Graphics;Engineering;
Terminal=false
StartupNotify=true
''')
db.commit()
db.close()
if script_dir != (data / 'scripts').resolve():
    shutil.copytree(script_dir, data / 'scripts', dirs_exist_ok=True, ignore=shutil.ignore_patterns('__pycache__'))
subprocess.run(['systemctl', '--user', 'daemon-reload'], check=True)
subprocess.run(['systemctl', '--user', 'enable', '--now', 'tflex-license-manager.service'], check=True)
print('Created launchers and Lutris entries; started local license manager.')
