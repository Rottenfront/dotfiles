{ pkgs, inputs }:

pkgs.stdenvNoCC.mkDerivation {
  pname = "mactahoe-icon-theme";
  version = "unstable";

  src = inputs.mactahoe-icons;

  nativeBuildInputs = with pkgs; [
    bash
    gtk3
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    export HOME="$TMPDIR"
    mkdir -p "$out/share/icons"

    patchShebangs .
    bash install.sh -d "$out/share/icons" -n MacTahoe -t default

    runHook postInstall
  '';
}
