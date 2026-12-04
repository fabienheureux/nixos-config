{ pkgs, lib }:

with pkgs;
let
  shared-packages = import ../shared/packages.nix { inherit pkgs; };
  # GUI apps come from Homebrew casks on Darwin (casks.nix): real .app bundles
  # in /Applications (Spotlight, signed vendor builds, self-updates).
  # zed-editor also has no aarch64-darwin cache on Hydra.
  darwin-shared-packages = lib.filter (p: p != zed-editor && p != teams) shared-packages;
in
darwin-shared-packages ++ [
  # D
  dockutil # Manage icons in the dock

  # F
  fswatch # File change monitor

  # Dev tools
  ngrok

  # Sync
  syncthing

  # VPN
  wireguard-tools # wg, wg-quick client
]
