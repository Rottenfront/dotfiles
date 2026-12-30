{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.services.cliphist) clipboardPackage extraOptions package;
  cliphist = "${lib.getExe package} ${lib.escapeShellArgs extraOptions}";
  vicinae = lib.getExe pkgs.vicinae;
  settings = (pkgs.formats.json { }).generate "vicinae-overrides.json" {
    providers.clipboard.preferences.monitoring = false;
  };
  clipboardPicker = pkgs.writeShellApplication {
    name = "vicinae-cliphist";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      history=$(${cliphist} list)
      [[ -n "$history" ]] || exit 0

      if ! selection=$(${vicinae} dmenu --placeholder "Search clipboard history…" --no-quick-look <<< "$history"); then
        exit 0
      fi
      [[ "$selection" =~ ^[0-9]+$'\t' ]] || exit 0

      # Finish decoding before changing the clipboard in case the entry was removed.
      payload=$(mktemp --tmpdir="$XDG_RUNTIME_DIR")
      trap 'rm -f -- "$payload"' EXIT
      ${cliphist} decode <<< "$selection" > "$payload"
      ${lib.getExe' clipboardPackage "wl-copy"} < "$payload"
    '';
  };
in
{
  home.packages = [
    pkgs.vicinae
    clipboardPicker
  ];

  systemd.user.services.vicinae = {
    Unit = {
      Description = "Vicinae launcher";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session-pre.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      ExecStart = "${vicinae} server";
      Environment = "VICINAE_OVERRIDES=${settings}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  xdg.desktopEntries.vicinae-cliphist = {
    name = "Clipboard History (cliphist)";
    exec = lib.getExe clipboardPicker;
    icon = "edit-paste";
    categories = [ "Utility" ];
  };
}
