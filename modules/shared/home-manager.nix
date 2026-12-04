{ config, pkgs, lib, ... }:

let name = "Fabien Le Frapper";
    user = "fabienlefrapper";
    email = "contact@fabienlefrapper.me"; in
{
  starship = {
    enable = true;
    enableFishIntegration = true;
  };

  # Shared shell configuration
  fish = {
    enable = true;
    interactiveShellInit = ''
      # Nix
      if test -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
        source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
      end

      # PATH additions
      fish_add_path $HOME/.local/bin
      fish_add_path $HOME/.local/share/bin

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

      # Editor
      set -gx EDITOR hx
      set -gx VISUAL hx
      set -gx ALTERNATE_EDITOR ""

      # Bitwarden CLI credentials from agenix secret
      if test -f $HOME/.config/bitwarden/api-key
        source $HOME/.config/bitwarden/api-key
      end

      # Aliases
      alias search="rg -p --glob '!node_modules/*'"
      alias diff="difft"
      alias ls="ls --color=auto"
      alias pn="pnpm"
      alias px="pnpx"

      # Django / Python
      alias djm="uv run python manage.py"
      alias djs="uv run python manage.py runserver"
      alias djsh="uv run python manage.py shell"
      alias djt="uv run pytest"
      alias djmg="uv run python manage.py migrate"
      alias djmm="uv run python manage.py makemigrations"
      alias djsu="uv run python manage.py createsuperuser"

      # uv
      alias uvs="uv sync"
      alias uvl="uv lock"

      # Git
      alias gsw="git switch"
      alias gswm="git switch main"
      alias gp="git push"
      alias gap="git add -p"
      alias gst="git stash"
      alias gsta="git stash apply"
      alias grb="git rebase origin/main"
      alias gri="git rebase -i"
      alias gpl="git pull origin main --rebase"
      alias grs="git reset"

      # pre-commit
      alias pca="pre-commit run --all-files"
      alias pcf="pre-commit run --files (git diff --name-only origin/main...HEAD)"

      # npm
      alias nrw="npm run watch"
      alias nrd="npm run dev"
      alias nrb="npm run build"
      alias nrt="npm run test"

      # make
      alias mkdb="make db-restore-local-from-prod"

      # Docker
      alias dps="docker ps"
      alias dcs="docker compose stop"
      alias dcu="docker compose up -d"

      # qobuz-dl
      alias qdl="uvx qobuz-dl dl"

      # nix shell helper
      function shell
        nix-shell '<nixpkgs>' -A $argv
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
