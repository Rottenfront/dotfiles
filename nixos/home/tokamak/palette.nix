{
  lib,
  colorFile ? ./TokamakDark.colors,
}:
let
  # Read the upstream KConfig palette for the GTK theme and KDE settings.
  readLine =
    state: line:
    let
      entry = builtins.match "([^#=]+)=(.*)" line;
    in
    if lib.hasPrefix "[" line && lib.hasSuffix "]" line then
      state
      // {
        group = lib.splitString "][" (lib.removeSuffix "]" (lib.removePrefix "[" line));
      }
    else if entry != null && state.group != [ ] then
      state
      // {
        settings = lib.recursiveUpdate state.settings (
          lib.setAttrByPath (state.group ++ [ (builtins.elemAt entry 0) ]) (builtins.elemAt entry 1)
        );
      }
    else
      state;

  inherit
    (lib.foldl' readLine {
      group = [ ];
      settings = { };
    } (lib.splitString "\n" (builtins.readFile colorFile)))
    settings
    ;

  color =
    group: role:
    let
      components = lib.take 3 (lib.splitString "," settings."Colors:${group}".${role});
      toHex = component: lib.toLower (lib.fixedWidthString 2 "0" (lib.toHexString (lib.toInt component)));
    in
    "#" + lib.concatMapStrings toHex components;
in
{
  inherit settings color;
}
