_:

# GUI apps on Darwin live here rather than in nixpkgs: real .app bundles in
# /Applications (Spotlight/Launchpad), vendor-signed builds, self-updates.
# CLI tools stay in nix (packages.nix). Exception: thunderbird stays in nix,
# home-manager programs.thunderbird (accounts, calendars) requires its package.
[
  # Browsers
  "firefox"
  "firefox@developer-edition"
  "google-chrome"

  # Communication
  "discord"
  "element"
  "microsoft-teams"
  "signal"
  "slack"
  "telegram"

  # Productivity
  "bitwarden"
  "obsidian"
  "raycast"
  "super-productivity" # nixpkgs lags behind GitHub releases

  # Dev tools
  "insomnia"
  "orbstack"
  "zed" # nixpkgs zed-editor has no aarch64-darwin cache, builds from source

  # Media & audio
  "vcv-rack"
  "vlc"
  "steam"
  "moonlight"

  # Utilities
  "appcleaner"
  "wireshark-app"
]
