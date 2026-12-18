{ pkgs, ... }:

{
  security.pam.services.sudo_local.touchIdAuth = true;

  # Set Git commit hash for darwin-version.
  system.stateVersion = 5;

  environment.systemPackages = with pkgs; [
    neovim
  ];
  programs.fish.shellAliases = {
    vi = "nvim";
    vim = "nvim";
  };

  homebrew = {
    enable = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
    taps = [
      {
        name = "anomalyco/tap";
        trusted = true;
      }
    ];
    casks = [
      {
        name = "anomalyco/tap/spaceman";
        greedy = true;
      }
      {
        name = "zen";
        greedy = true;
      }
      {
        name = "ghostty";
        greedy = true;
      }
      {
        name = "raycast";
        greedy = true;
      }
      {
        name = "spotify";
        greedy = true;
      }
      {
        name = "ungoogled-chromium";
        greedy = true;
      }
      {
        name = "1password";
        greedy = true;
      }
      {
        name = "1password-cli";
        greedy = true;
      }
      {
        name = "tine";
        greedy = true;
      }
    ];
    onActivation = {
      cleanup = "zap";
      autoUpdate = true;
      upgrade = true;
      extraFlags = [ "--force-cleanup" ];
    };
  };

  power.sleep.display = 5;

  system.defaults = {
    ".GlobalPreferences"."com.apple.mouse.scaling" = 0.6875;
    NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = true;
    NSGlobalDomain.ApplePressAndHoldEnabled = false;
    NSGlobalDomain.AppleShowAllFiles = true;
    NSGlobalDomain."com.apple.springing.delay" = 0.5;
    NSGlobalDomain."com.apple.springing.enabled" = true;
    NSGlobalDomain."com.apple.trackpad.forceClick" = true;
    dock.autohide = true;
    dock.launchanim = false;
    dock.mineffect = "scale";
    dock.minimize-to-application = true;
    dock.mru-spaces = false;
    dock.orientation = "left";
    dock.show-recents = false;
    dock.tilesize = 32;
    finder.ShowPathbar = true;
    loginwindow.LoginwindowText = "ramoska";
  };
}
