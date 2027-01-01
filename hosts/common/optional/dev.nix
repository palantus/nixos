{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    rustc
    clippy #linter
    gcc
    rustfmt
    cargo
    cargo-audit
    gh # Github cli
    python3
    file
  ];
}
