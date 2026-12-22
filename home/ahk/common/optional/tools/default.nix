{ config, pkgs, ... }:
{
  imports = [ 
    ./transmission.nix 
    ./yazi.nix
  ];

  home.packages = builtins.attrValues {
    inherit (pkgs)
      # Development
      # tokei

      # Device imaging
      # rpi-imager

      # Productivity
      # drawio
      satty
      slurp
      grimblast
      libreoffice
      # tmux

      # Privacy
      #veracrypt
      #keepassxc

      # Web sites
      # zola

      # Media production
      # audacity
      # blender-hip # -hip variant includes h/w accelrated rendering with AMD RNDA gpus
      gimp
      inkscape

      # VM and RDP
      remmina
      freerdp

      obsidian
      ;
  };

  xdg.desktopEntries.ncdu = {
    name = "ncdu";
    genericName = "Disk Usage Analyzer";
    exec = "${pkgs.ncdu}/bin/ncdu -x ${config.home.homeDirectory}";
    terminal = true;
    categories = [ "System" "Utility" ];
  };
}
