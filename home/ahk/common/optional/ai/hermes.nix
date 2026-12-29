{ inputs, lib, pkgs, ... }:
let
  upstream = inputs.hermes-agent.packages.${pkgs.system}.default;
  pmPackages = lib.filterAttrs (_: lib.isDerivation) (
    pkgs.callPackage "${inputs.hermes-agent}/nix/pm-packages.nix" { }
  );
  pmPackagesWithCompatiblePatchelf =
    if pkgs.patchelf.version == "0.15.2" then
      # Hermes' bundled workaround targets patchelf 0.19.2 and won't apply to 0.15.2.
      lib.mapAttrs (_: package: package.overrideAttrs (old: {
        nativeBuildInputs = map
          (input: if lib.getName input == "patchelf" then pkgs.patchelf else input)
          (old.nativeBuildInputs or [ ]);
      })) pmPackages
    else
      pmPackages;
  hermes = upstream.override { pmPackages = pmPackagesWithCompatiblePatchelf; };
  cuaDriver = pmPackagesWithCompatiblePatchelf.cua-driver.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [
      pkgs.libxkbcommon
      pkgs.libx11
      pkgs.libxi
      pkgs.libxtst
    ];
  });
in
{
  home.packages = [
    hermes
    hermes.hermesDesktop
    cuaDriver
  ];

  home.sessionVariables.HERMES_CUA_DRIVER_CMD = "${cuaDriver}/bin/cua-driver";
  home.sessionVariables.CUA_DRIVER_RS_ENABLE_WAYLAND = "1";
}
