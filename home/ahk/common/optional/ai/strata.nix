{ pkgs, ... }:
let
  version = "0.2.33";
  strata = pkgs.appimageTools.wrapType2 {
    pname = "strata";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/Niko1221/Strata/releases/download/v${version}/Strata-${version}-linux-x86_64.AppImage";
      hash = "sha256-0+wOcXmNsUswtj3ZOegXM4rfwQgP3ghQbGZfIPxE8Ak=";
    };
    extraPkgs = appPkgs: [ appPkgs.webkitgtk_4_1 ];
    meta = {
      description = "Desktop app for local AI inference";
      homepage = "https://github.com/Niko1221/Strata";
      mainProgram = "strata";
      platforms = [ "x86_64-linux" ];
    };
  };
  desktopItem = pkgs.makeDesktopItem {
    name = "strata";
    desktopName = "Strata";
    genericName = "Local AI inference";
    comment = "Run local AI models on this computer";
    exec = "strata";
    terminal = false;
    categories = [ "Utility" "Development" ];
  };
in
{
  home.packages = [ strata desktopItem ];
}
