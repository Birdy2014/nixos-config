{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.my.desktop = {
    enable = lib.mkEnableOption "the desktop module";

    colorscheme = lib.mkOption {
      type = lib.types.enum [
        "gruvbox-material-dark"
        "gruvbox-material-light"
        "catppuccin-frappe"
        "catppuccin-macchiato"
        "catppuccin-latte"
        "onedark-dark"
        "onedark-darker"
      ];
      default = "gruvbox-material-dark";
      description = "Which colorscheme to use";
    };

    screens = {
      primary = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        description = "Name of primary screen as shown by `swaymsg -t get_outputs`";
      };

      secondary = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        description = "Name of secondary screen as shown by `swaymsg -t get_outputs`";
      };
    };
  };

  config = lib.mkIf (config.my.desktop.enable) {
    hardware.graphics.enable = true;

    security = {
      rtkit.enable = true;
      polkit.enable = true;
    };

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    programs.dconf.enable = true;

    services.udisks2.enable = true;

    # Needed for greetd to load zsh configuration, including environment variables.
    # Maybe also useful in other cases?
    programs.zsh.enable = true;

    # Needed for mDNS
    networking.firewall.allowedUDPPorts = [ 5353 ];
    services.resolved.settings.Resolve.LLMNR = "false";

    # silent boot
    boot.consoleLogLevel = 3;
    boot.kernelParams = [ "quiet" ];
    boot.plymouth.enable = true;

    services.greetd = lib.mkIf config.my.home.enable {
      enable = true;
      settings.default_session = {
        user = "greeter";
        command = "${lib.getExe pkgs.tuigreet} --remember --cmd niri-session";
      };
    };
  };
}
