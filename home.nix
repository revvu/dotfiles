{ config, lib, pkgs, user, vision, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  npmGlobals = {
    "pi" = "@earendil-works/pi-coding-agent";
    "gh-axi" = "gh-axi";
    "chrome-devtools-axi" = "chrome-devtools-axi";
    "lavish-axi" = "lavish-axi";
    "tasks-axi" = "tasks-axi";
    "quota-axi" = "quota-axi";
    "sentry" = "sentry";
  };
  uvTools = {
    "claude-swap" = "claude-swap";
  };
  launchdPath = lib.concatStringsSep ":" [
    "/Users/${user}/.npm-global/bin"
    "/Users/${user}/.local/bin"
    "/etc/profiles/per-user/${user}/bin"
    "/run/current-system/sw/bin"
    "/nix/var/nix/profiles/default/bin"
    "/opt/homebrew/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];
in

{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    jq
    lazygit
    helix
    nodejs
    gh
    pnpm
    uv
    postgresql_17
    mupdf
    qpdf
    tree
    actionlint
    shellcheck
    monolith
    nerd-fonts.hack
  ];
  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "hx";
  home.sessionVariables.NPM_CONFIG_PREFIX = "${config.home.homeDirectory}/.npm-global";
  home.sessionPath = [
    "${config.home.homeDirectory}/.npm-global/bin"
    "${config.home.homeDirectory}/.local/bin"
  ];

  home.activation.selfUpdatingTools = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    (
      mkdir -p "$HOME/.local/bin"
      export PATH="$HOME/.local/bin:${pkgs.curl}/bin:/usr/bin:/bin:$PATH"
      [ -x "$HOME/.no-mistakes/bin/no-mistakes" ] || curl -fsSL https://raw.githubusercontent.com/kunchenguid/no-mistakes/main/docs/install.sh | NO_MISTAKES_LINK_DIR="$HOME/.local/bin" sh
      [ -x "$HOME/.local/bin/treehouse" ] || curl -fsSL https://kunchenguid.github.io/treehouse/install.sh | sh
      [ -x "$HOME/.local/bin/cursor-agent" ] || curl -fsS https://cursor.com/install | bash
    )
  '';


  home.activation.npmGlobals = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export NPM_CONFIG_PREFIX="$HOME/.npm-global"
    export PATH="${pkgs.nodejs}/bin:$PATH"
    ${lib.concatStringsSep "\n    " (lib.mapAttrsToList
      (bin: pkg: ''[ -x "$HOME/.npm-global/bin/${bin}" ] || npm install -g ${pkg}'')
      npmGlobals)}
  '';

  home.activation.uvTools = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${lib.concatStringsSep "\n    " (lib.mapAttrsToList
      (bin: pkg: ''[ -x "$HOME/.local/bin/${bin}" ] || ${pkgs.uv}/bin/uv tool install ${pkg}'')
      uvTools)}
  '';

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv zsh)"
    '';
    initContent = ''
      bindkey '^f' autosuggest-accept
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      cc = "claude --dangerously-skip-permissions";
      co = "codex --full-auto";
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "revvu";
      email = "reevu.adakroy@gmail.com";
    };
    settings.credential."https://github.com".helper = [ "" "!gh auth git-credential" ];
    ignores = [ "**/.claude/settings.local.json" ];
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
    };
  };

  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/helix".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/helix";

  home.file.".config/herdr/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr/config.toml";
  launchd.agents.herdr = {
    enable = true;
    config = {
      ProgramArguments = [ "/opt/homebrew/bin/herdr" "server" ];
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      EnvironmentVariables.PATH = launchdPath;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/herdr-server.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/herdr-server.log";
    };
  };
  launchd.agents.cswap-auto = {
    enable = true;
    config = {
      ProgramArguments = [ "/Users/${user}/.local/bin/cswap" "auto" "--model" "Fable" ];
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      EnvironmentVariables.PATH = launchdPath;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/cswap-auto.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/cswap-auto.log";
    };
  };
  launchd.agents.audit = {
    enable = true;
    config = {
      ProgramArguments = [ "${dotfiles}/bin/audit-page" "--scheduled" ];
      StartCalendarInterval = [ { Weekday = 0; Hour = 21; Minute = 10; } ];
      EnvironmentVariables.PATH = launchdPath;
      EnvironmentVariables.NPM_CONFIG_PREFIX = config.home.sessionVariables.NPM_CONFIG_PREFIX;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/audit.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/audit.log";
    };
  };
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    settings="$HOME/.claude/settings.json"
    if [ -L "$settings" ] || [ ! -e "$settings" ]; then
      rm -f "$settings"
      install -m 644 ${./home/.claude/settings.seed.json} "$settings"
    fi
  '';


  home.file.".claude/statusline.py".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/statusline.py";

  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/global-agents.md";
  home.file.".codex/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/global-agents.md";
  home.file.".pi/agent/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/global-agents.md";
  home.file.".claude/reevu.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/reevu.md";
  home.file.".codex/reevu.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/reevu.md";
  home.file.".pi/agent/reevu.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/reevu.md";
  home.file.".claude/skills/lavish-page".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/skills/lavish-page";
  home.file.".codex/skills/lavish-page".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/skills/lavish-page";
  home.file.".claude/skills/systems-breakdown".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/skills/systems-breakdown";
  home.file.".codex/skills/systems-breakdown".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/skills/systems-breakdown";
  home.file.".claude/skills/catch-me-up".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/skills/catch-me-up";
  home.file.".claude/skills/messenger".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/skills/messenger";
  home.file.".claude/skills/vision".source = "${vision}/skills/vision";
  home.file.".claude/agents/orchestrator.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/agents/orchestrator.md";
  home.file.".claude/skills/demo-video".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/github/gallopify-playground/demo-kit/.claude/skills/demo-video";
  home.file.".claude/skills/note-post".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/github/gallopify-playground/demo-kit/.claude/skills/note-post";
  home.file.".claude/hooks/lavish-review-gate".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/bin/lavish-review-gate";
  home.file."github/.lavish-shared/lavish-skin.css".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/lavish/plain-skin.css";

  home.file.".config/doctor/declared.json".text = builtins.toJSON {
    npm = builtins.attrNames npmGlobals;
    uv = builtins.attrNames uvTools;
    localBin = [ "agent" "cursor" "cursor-agent" "cswap" "no-mistakes" "treehouse" ];
    exempt = {
      brews = [ ];
      casks = [ "wezterm" "brave-browser" "google-chrome" "opensuperwhisper" ];
      taps = [ "my-monkeys/tap" "automic-vault/isotopes" ];
    };
  };
}
