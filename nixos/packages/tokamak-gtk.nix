{
  colloid-gtk-theme,
  lib,
  palette,
  sassc,
  stdenvNoCC,
  writeText,
}:
let
  inherit (palette) color;
  name = "Tokamak-Dark";
  window = color "Window" "BackgroundNormal";
  text = color "Window" "ForegroundNormal";
  muted = color "Window" "ForegroundInactive";
  view = color "View" "BackgroundNormal";
  header = color "Header" "BackgroundNormal";
  sidebar = color "Complementary" "BackgroundAlternate";
  button = color "Button" "BackgroundNormal";
  tooltip = color "Tooltip" "BackgroundNormal";
  accent = color "Selection" "BackgroundNormal";
  accentText = color "Selection" "ForegroundNormal";
  link = color "View" "ForegroundLink";
  visited = color "View" "ForegroundVisited";
  warning = color "Window" "ForegroundNeutral";
  negative = color "Window" "ForegroundNegative";
  positive = color "Window" "ForegroundPositive";

  sassColors = {
    primary = accent;
    indicator = accent;
    background = window;
    surface = header;
    base = view;
    base-alt = sidebar;
    titlebar = header;
    titlebar-backdrop = window;
    sidebar = sidebar;
    button = button;
    entry = button;
    popover = tooltip;
    tooltip = tooltip;
    text = text;
    text-secondary = muted;
    titlebar-text = text;
    link = link;
    link-visited = visited;
    warning = warning;
    error = negative;
    success = positive;
  };

  gtk2 = writeText "tokamak-gtkrc" ''
    gtk-color-scheme = "fg_color:${text}\nbg_color:${window}\nbase_color:${view}\ntext_color:${text}\nselected_bg_color:${accent}\nselected_fg_color:${accentText}\nlink_color:${link}\nvisited_link_color:${visited}"

    style "tokamak-default" {
      bg[NORMAL] = "${window}"
      bg[PRELIGHT] = "${header}"
      bg[ACTIVE] = "${header}"
      bg[SELECTED] = "${accent}"
      bg[INSENSITIVE] = "${window}"
      fg[NORMAL] = "${text}"
      fg[PRELIGHT] = "${text}"
      fg[ACTIVE] = "${text}"
      fg[SELECTED] = "${accentText}"
      fg[INSENSITIVE] = "${muted}"
      base[NORMAL] = "${view}"
      base[ACTIVE] = "${accent}"
      base[SELECTED] = "${accent}"
      base[INSENSITIVE] = "${window}"
      text[NORMAL] = "${text}"
      text[ACTIVE] = "${accentText}"
      text[SELECTED] = "${accentText}"
      text[INSENSITIVE] = "${muted}"
      GtkWidget::link-color = "${link}"
      GtkWidget::visited-link-color = "${visited}"
    }

    style "tokamak-control" = "tokamak-default" {
      bg[NORMAL] = "${button}"
    }

    style "tokamak-tooltip" = "tokamak-default" {
      bg[NORMAL] = "${tooltip}"
    }

    class "GtkWidget" style "tokamak-default"
    widget_class "*<GtkButton>*" style "tokamak-control"
    widget "gtk-tooltip*" style "tokamak-tooltip"
  '';

  # Keep libadwaita's foreground accent legible against dark backgrounds.
  gtk4Colors = writeText "tokamak-gtk4-colors.css" ''
    @define-color accent_color ${link};
    :root {
      --accent-bg-color: ${accent};
      --accent-fg-color: ${accentText};
      --accent-color: ${link};
      --window-bg-color: ${window};
      --window-fg-color: ${text};
      --view-bg-color: ${view};
      --view-fg-color: ${text};
      --headerbar-bg-color: ${header};
      --headerbar-fg-color: ${text};
      --headerbar-backdrop-color: ${window};
      --sidebar-bg-color: ${sidebar};
      --sidebar-fg-color: ${text};
      --popover-bg-color: ${tooltip};
      --popover-fg-color: ${text};
      --destructive-color: ${negative};
      --error-color: ${negative};
      --success-color: ${positive};
      --warning-color: ${warning};
    }
  '';
in
stdenvNoCC.mkDerivation {
  pname = "tokamak-gtk-theme";
  inherit (colloid-gtk-theme) version src;
  nativeBuildInputs = [ sassc ];

  postPatch = ''
    cp src/sass/_tweaks.scss src/sass/_tweaks-temp.scss

  ''
  + lib.concatStringsSep "\n" (
    lib.mapAttrsToList (variable: value: ''
      grep -q '^[$]${variable}:' src/sass/_colors.scss
      sed -i 's/^\([$]${variable}:\).*/\1 ${value};/' src/sass/_colors.scss
    '') sassColors
  );

  installPhase = ''
    runHook preInstall

    theme="$out/share/themes/${name}"
    install -Dm644 ${gtk2} "$theme/gtk-2.0/gtkrc"
    for gtk in 3.0 4.0; do
      mkdir -p "$theme/gtk-$gtk"
      cp -r src/assets/gtk/symbolics "$theme/gtk-$gtk/assets"
      sassc -t expanded "src/main/gtk-$gtk/gtk-Dark.scss" "$theme/gtk-$gtk/gtk.css"
      ln -s gtk.css "$theme/gtk-$gtk/gtk-dark.css"
    done
    cat ${gtk4Colors} >> "$theme/gtk-4.0/gtk.css"
    install -Dm644 LICENSE "$out/share/licenses/tokamak-gtk-theme/LICENSE"

    runHook postInstall
  '';

  passthru.themeName = name;
  meta = {
    description = "Tokamak palette for GTK 2, GTK 3 and GTK 4, using Colloid for GTK 3 and GTK 4";
    inherit (colloid-gtk-theme.meta) homepage license platforms;
  };
}
