{ config, lib, ... }:

{
  config = lib.mkIf config.wayland.windowManager.niri.enable {
    wayland.windowManager.niri.settings._children = [
      {
        window-rule = {
          match._props = {
            app-id = "^.virt-manager-wrapped$";
            title = "^.+ on QEMU/KVM(: .+)?$";
          };
          default-column-width.proportion = 0.5;
        };
      }
    ]
    ++ map (command: { spawn-at-startup = command; }) [
      "element-desktop"
      "vesktop"
      "thunderbird"
    ];
  };
}
