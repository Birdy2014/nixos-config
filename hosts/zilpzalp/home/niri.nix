{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.wayland.windowManager.niri.enable {
    wayland.windowManager.niri.settings._children = [
      {
        window-rule = {
          match._props.app-id = "^element$";
          open-on-workspace = "05";
          open-maximized = true;
          open-focused = false;
        };
      }
      { spawn-at-startup = (lib.getExe pkgs.networkmanagerapplet); }
    ];
  };
}
