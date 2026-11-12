{ pkgs, pi-agent, ... }:

{
  environment.systemPackages = with pkgs; [
    docker
    docker-compose
    docker-credential-helpers
    colima
    kubectl
    kubelogin-oidc
    google-cloud-sdk
    rclone
    k3d
    k9s
    telepresence2
    kubernetes-helm
    hyperfine
    lazydocker
    prometheus
    glab
    nodejs_27
    pi-agent.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Language servers
    gopls # Go LSP
    typescript-language-server # TypeScript/JavaScript LSP
    phpactor # PHP LSP
    intelephense # PHP LSP used by claude-code oficial PHP LSP plugin

    # Tree-sitter parsers
    vimPlugins.nvim-treesitter-parsers.go
    vimPlugins.nvim-treesitter-parsers.javascript
    vimPlugins.nvim-treesitter-parsers.php
    vimPlugins.nvim-treesitter-parsers.typescript
    vimPlugins.nvim-treesitter-parsers.twig
    vimPlugins.nvim-treesitter-parsers.html
  ];
  launchd.user.agents.colima = {
    serviceConfig = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''${pkgs.colima}/bin/colima start >> "$HOME/Library/Logs/colima.log" 2>> "$HOME/Library/Logs/colima.err.log"''
      ];
      RunAtLoad = true;
    };
  };

  homebrew = {
    casks = [
      {
        name = "phpstorm";
        greedy = true;
      }
      {
        name = "pycharm";
        greedy = true;
      }
      {
        name = "goland";
        greedy = true;
      }
      {
        name = "slack";
        greedy = true;
      }
      {
        name = "bruno";
        greedy = true;
      }
      {
        name = "sequel-ace";
        greedy = true;
      }
      {
        name = "claude-code";
        greedy = true;
      }
      {
        name = "codex";
        greedy = true;
      }
    ];
    brews = [
      "hunk"
      "logcli"
    ];
  };
}
