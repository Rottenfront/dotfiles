# T-FLEX CAD 17 и DOCs 17 в Wine на NixOS

Скрипты установки в отдельный префикс `~/Games/tflex-cad17`, подготовленные для
Lutris, GE-Proton и Hyprland/XWayland. Windows и виртуальная машина не нужны.
Сервер лицензий и адрес сервера DOCs задаются отдельно после установки.

## Повторная установка

Нужны установленные `umu-run`, `steam-run`, Lutris, Python 3, curl, 7z и
cabextract, а также GE-Proton в:

```text
~/.steam/steam/compatibilitytools.d/GE-Proton11-17-x86_64
```

Положить архивы в `~/Downloads`:

```text
T-FLEX CAD 17.zip              # содержит T-FLEX CAD 17/T-FLEX CAD 17.msi
T-FLEX DOCs 17 Client.zip       # содержит T-FLEX DOCs 17/T-FLEX DOCs 17.msi
```

Из корня репозитория:

```bash
nix shell nixpkgs#cabextract nixpkgs#p7zip --command bash nix-apps/tflex17/install.sh
bash nix-apps/tflex17/verify.sh
```

Установку можно повторно запустить после ошибки: завершённые этапы отмечаются
в `~/Games/tflex-cad17/setup-logs/*.done`. Скрипт не удаляет существующий префикс.
Для установки с нуля нужно заранее выбрать другой путь или перенести старый
префикс вручную. Не использовать префикс с посторонними приложениями.

Компоненты загружаются с официального сайта:
<https://tflex.ru/downloads/Prerequisites_T-FLEX_Linux.zip>.
Проверяется SHA-256 набора, использованного при настройке 2026-12-07:

```text
8ee2768114b53b880eb9f38e13c24f5053dd023408c7f6b8621827a785b131be
```

Архивы и проприетарные компоненты в репозиторий не включены. Если официальный
архив обновится, проверка остановит установку; новый хеш можно задать через
`TFLEX_COMPONENTS_SHA256` после проверки нового набора.

Другие пути к архивам: `TFLEX_CAD_ARCHIVE`, `TFLEX_DOCS_ARCHIVE`,
`TFLEX_COMPONENTS_ARCHIVE`. Для другого раннера: `TFLEX_PROTON_PATH`.
Текущий раннер — GE-Proton11-17; первоначальная установка выполнялась с
GE-Proton11-12. После обновления раннера нужно обновить его имя в конфигурации
Lutris и запускателе либо задать `TFLEX_PROTON_PATH` для запуска из терминала.

## Файлы

- `prepare.sh` — загрузка и распаковка исходников в `setup-sources` префикса.
- `setup.sh` — создание префикса, .NET 4.8, VC++ 2019, D3DCompiler 47, шрифты,
  Access Database Engine, компоненты T-FLEX, CAD и DOCs.
- `postinstall.sh` — нативный загрузчик .NET, ADO и настройки T-FLEX.
- `dotnet-registry.sh` — InstallRoot обеих архитектур и выбор нативного mscoree.
- `repair-uia.sh` — нативная UIAutomationCore обеих архитектур для WPF.
- `prepare-locale.sh` — полный архив локалей glibc с русским языком в
  `~/.local/share/tflex17/locales`, закреплённый от сборки мусора Nix.
- `repair-locale.sh` — русская системная локаль Wine, ACP 1251/OEM 866;
  требует закрытых CAD/DOCs и останавливает только их wineserver.
- `repair-msxml.sh` — нативный MSXML3 из набора T-FLEX и MSXML6 SP2 через
  Winetricks. Предыдущие библиотеки и overrides сохраняются в `setup-backups/msxml`.
- `repair-wpf-rendering.sh` — программная отрисовка панелей WPF; ускорение
  OpenGL в 3D-виде CAD остаётся включённым.
- `graphics-check.sh`, `gl-check.cs` — диагностическое окно OpenGL: сведения
  о драйвере, отрисовка треугольника и проверка цвета пикселя.
- `codedom-check.sh`, `codedom-check.cs` — динамическая компиляция C# из
  запущенного .NET-процесса, которая используется панелью установок CAD.
- `locale-check.sh`, `locale-check.cs` — Windows LCID/ACP и преобразование
  кириллицы из CP1251; `msxml-check.sh` — чтение кириллицы через MSXML 3/6.
- `d3d-check.sh` — создание устройства Direct3D 11 и компиляция HLSL-шейдера.
- `run-cad-compat.sh` — пробный запуск CAD с Mesa OpenGL 3.2 / GLSL 330,
  как в официальном запускателе T-FLEX для Wine. Перед запуском закрыть предыдущий экземпляр CAD.
- `run-cad-gl33.sh` — запуск с проверенными OpenGL 3.3 / GLSL 330.
- `finalize.py` — пользовательский Sentinel/HASP, ярлыки и записи в Lutris;
  перед первой правкой делает резервную копию базы Lutris.
- `tflex17` — установленный запускатель `~/.local/bin/tflex17`.
- `verify.sh`, `check.cs` — проверка CLR/ADO/UIAutomation x64 и x86, HTTP панели лицензий,
  затем открытие CAD и DOCs. Проверка не подтверждает работу с сервером кафедры.

Важные особенности: исходники хранятся в домашнем каталоге, поскольку umu на
NixOS имеет отдельный `/tmp`. .NET 4.8 ставится напрямую в режиме Windows 7,
после чего возвращается Windows 10. Загрузчик mscoree берётся из официального
дистрибутива .NET 4, входящего в набор T-FLEX. InstallRoot задаётся отдельно,
поскольку прямая установка .NET 4.8 не всегда создаёт его.
Для WPF также устанавливается нативная UIAutomationCore из того же пакета .NET 4.

Обычный запускатель и конфигурации Lutris задают `MESA_GL_VERSION_OVERRIDE=3.3`
и `MESA_GLSL_VERSION_OVERRIDE=330`. На RX 9070 XT / Mesa 26.3.1 это устраняет
синий 3D-вид. Переменные также передаются DOCs, чтобы запускаемый из него CAD
получал то же окружение. Пользователь подтвердил отображение резьбы после
перезапуска CAD с выбранными настройками графики. Изменения режима графики
в CAD нужно проверять после полного закрытия и повторного запуска программы.
При повторной установке также снять «Не показывать резьбы» в параметрах графики.

Русская локаль задаётся только запускателям T-FLEX. Помимо `LANG` и `LC_ALL`
необходим `HOST_LC_ALL=ru_RU.UTF-8`: Proton иначе сбрасывает LC_ALL, и старые
ANSI-функции продолжают использовать CP1252. Архив всех локалей glibc берётся
через `nixpkgs#glibcLocales`; язык NixOS не изменяется. Для уже созданного
англоязычного префикса, после закрытия CAD/DOCs:

```bash
bash nix-apps/tflex17/prepare-locale.sh
python3 nix-apps/tflex17/finalize.py
bash nix-apps/tflex17/repair-locale.sh
bash nix-apps/tflex17/locale-check.sh
```

Программные проверки подтверждают ACP 1251, OEM 866, LCID 0419, чтение XML с
кириллицей через MSXML3/MSXML6 и создание устройства D3D11 уровня 11.0.

Проверены CLR, ADO и UIAutomation в обеих архитектурах, HTTP Sentinel,
подключение DOCs к серверу и загрузка файлов, активация CAD сетевой лицензией,
отображение модели и резьбы, создание оформления 2D после исправления локали.
Панель «Установки» ранее периодически оставалась пустой; её стабильность после
последних изменений WPF ещё нужно проверить при обычной работе.

## Запуск и лицензия

```bash
~/.local/bin/tflex17 cad
~/.local/bin/tflex17 docs
~/.local/bin/tflex17 winecfg
```

Можно запускать и из Lutris/меню приложений. После изменения базы открытый
Lutris может потребовать перезапуска.

Панель лицензирования: <http://localhost:1947> → Configuration → Access to
Remote License Managers. Адрес кафедрального сервера вводится там; его нет
в скриптах. Адрес сервера DOCs задаётся в самом клиенте.

```bash
systemctl --user status tflex-license-manager.service
journalctl --user -u tflex-license-manager.service
```

Состояние Sentinel: `~/.local/share/tflex17/license-state/`.
Резервная копия базы Lutris: `~/.local/share/tflex17/lutris-before-tflex17.db`.
Журналы приложений: `~/Games/tflex-cad17/logs/`, установки: `setup-logs/`.
Копия скриптов сохраняется в `~/.local/share/tflex17/scripts/`.

Официальные инструкции:
[CAD 17](https://tflex.ru/downloads/Installation_Guide_Linux.pdf),
[DOCs 17](https://tflex.ru/downloads/Installation_Guide_Client_T-FLEX_DOCs_Linux.pdf).
