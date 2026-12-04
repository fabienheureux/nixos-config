# Portable terminal setup (fish + starship + helix), a plain home-manager module.
# Also consumed by the homelab repo (bigmac) straight from GitHub:
#   imports = [ "${nixos-config}/modules/shared/terminal.nix" ];
# so keep it host-agnostic: macOS/workstation-only bits stay in home-manager.nix,
# and only use options that exist on home-manager's stable release.
{ pkgs, ... }:
{
  home.packages = with pkgs; [ helix ripgrep difftastic ];

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      # PATH additions
      fish_add_path $HOME/.local/bin
      fish_add_path $HOME/.local/share/bin

      # Editor
      set -gx EDITOR hx
      set -gx VISUAL hx
      set -gx ALTERNATE_EDITOR ""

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

  xdg.configFile."helix/config.toml".text = ''
    theme = "gruvbox_light"

    [editor]
    mouse = false

    [editor.file-picker]
    hidden = false
  '';

  xdg.configFile."helix/languages.toml".text = ''
    [[language]]
    name = "html"
    language-servers = [ "tailwindcss-ls", "vscode-html-language-server", "djlsp" ]
    auto-format = false
    formatter = { command = "uvx", args = ["djade", "-"] }

    [language-server.djlsp]
    command = "uvx"
    args = ["--from", "django-template-lsp", "djlsp"]

    [[language]]
    name = "css"
    language-servers = [ "vscode-css-language-server", "tailwindcss-ls" ]
    formatter = { command = "npx", args = ["prettier", "--parser", "css"] }

    [[language]]
    name = "javascript"
    formatter = { command = "npx", args = ["prettier", "--parser", "babel"] }

    [[language]]
    name = "typescript"
    language-servers = [ "typescript-language-server", "vscode-eslint-language-server" ]
    formatter = { command = "npx", args = ["prettier", "--parser", "typescript"] }

    [[language]]
    name = "python"
    roots = ["pyproject.toml", ".git", ".venv/", "poetry.lock"]
    language-servers = ["pyright", "ruff"]
    formatter = { command = "ruff", args = ["format", "-"]}

    [[language]]
    name = "rust"
    language-servers = [ "rust-analyzer" ]
    formatter = { command = "rustfmt" }

    [language-server.pyright]
    command = "uvx"
    args = ["--from", "pyright", "pyright-langserver", "--stdio"]

    [language-server.ruff]
    command = "uvx"
    args = ["ruff", "server"]

    [language-server.tailwindcss-ls]
    command = "tailwindcss-language-server"
    args = ["--stdio"]
    config = { userLanguages = { html = "html", css = "css", javascript = "javascript", typescript = "typescript" } }
  '';
}
