{pkgs, ...}: {
  time.timeZone = "Europe/Zurich";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  services.journald.settings.Journal.SystemMaxUse = "1G";

  boot.kernel.sysctl = {
    "vm.swappiness" = 25;
  };

  # Stop spamming dmesg with this.
  networking.firewall.logRefusedConnections = false;

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  # Try to save some space.
  documentation = {
    enable = false;
    doc.enable = false;
    info.enable = false;
    man.enable = false;
    nixos.enable = false;
  };

  nix = {
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 5d";
      persistent = false;
    };

    optimise = {
      automatic = true;
      dates = ["weekly"];
    };
  };

  # Don't copy nixpkgs source to hosts.
  nixpkgs.flake = {
    setFlakeRegistry = false;
    setNixPath = false;
  };

  environment.systemPackages = with pkgs; [
    btop
    sqlite-interactive
    duf
    jq
  ];

  environment.shellAliases = {
    l = "ls -luh";
  };
}
