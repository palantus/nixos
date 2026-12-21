{ pkgs, ... }:
{
  imports = [
    # Packages with custom configs go here

    # ./hyprland
    ./niri
    ./noctalia


    ########## Utilities ##########
    # ./services/dunst.nix # Notification daemon
    # ./waybar.nix # infobar
    # ./rofi.nix # app launcher
  ];
  home.packages = [
    pkgs.imv
    pkgs.pulseaudio
    pkgs.pavucontrol # gui for pulseaudio server and volume controls
    pkgs.wl-clipboard # wayland copy and paste
    # pkgs.galculator # gtk based calculator
  ];

  xdg.configFile."imv/config".text = ''
    [binds]
    n = next
    p = prev
  '';
}
