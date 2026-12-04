{ config, pkgs, lib, ... }:

let name = "Fabien Le Frapper";
    user = "fabienlefrapper";
    email = "contact@fabienlefrapper.me"; in
{
  # Workstation-only fish bits; the portable shell setup (aliases, editor,
  # starship, helix) lives in ./terminal.nix, shared with the homelab repo.
  fish = {
    enable = true;
    interactiveShellInit = ''
      # Nix
      if test -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
        source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
      end

      # mise version manager
      # ruby-build compiles Ruby from source and can't find libyaml (psych ext):
      # nixpkgs splits headers into a separate `dev` output that never lands in
      # the profile, so point at the store paths directly.
      set -gx CPPFLAGS "-I${pkgs.libyaml.dev}/include"
      set -gx LDFLAGS "-L${pkgs.libyaml.out}/lib"
      set -gx PKG_CONFIG_PATH "${pkgs.libyaml.dev}/lib/pkgconfig"
      mise activate fish | source

      # Homebrew (casks are declared in modules/darwin/casks.nix)
      if test -x /opt/homebrew/bin/brew
        /opt/homebrew/bin/brew shellenv fish | source
      end

      # OrbStack integration
      source ~/.orbstack/shell/init2.fish 2>/dev/null || true

      # Scaleway CLI autocomplete
      eval (scw autocomplete script shell=fish)

      # Bitwarden CLI credentials from agenix secret
      if test -f $HOME/.config/bitwarden/api-key
        source $HOME/.config/bitwarden/api-key
      end
    '';
  };

  git = {
    enable = true;
    ignores = [ "*.swp" ];
    lfs = {
      enable = true;
    };
    settings = {
      user.name = name;
      user.email = email;
      init.defaultBranch = "main";
      core = {
        editor = "hx";
        autocrlf = "input";
      };
      commit.gpgsign = true;
      pull.rebase = true;
      rebase.autoStash = true;
    };
  };

  ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [
      (lib.mkIf pkgs.stdenv.hostPlatform.isLinux
        "/home/${user}/.ssh/config_external"
      )
      (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin
        "/Users/${user}/.ssh/config_external"
      )
    ];
    matchBlocks = {
      "*" = {
        sendEnv = [ "LANG" "LC_*" ];
        hashKnownHosts = true;
      };
      "github.com" = {
        identitiesOnly = true;
        identityFile = [
          (lib.mkIf pkgs.stdenv.hostPlatform.isLinux
            "/home/${user}/.ssh/id_github"
          )
          (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin
            "/Users/${user}/.ssh/id_github"
          )
        ];
      };
      "git.deuxfleurs.fr" = {
        identitiesOnly = true;
        identityFile = [
          (lib.mkIf pkgs.stdenv.hostPlatform.isLinux
            "/home/${user}/.ssh/id_deuxfleurs"
          )
          (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin
            "/Users/${user}/.ssh/id_deuxfleurs"
          )
        ];
      };
    };
  };
}
