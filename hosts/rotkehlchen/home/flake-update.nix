{ lib, pkgs, ... }:

{
  systemd.user.services.flake-update.Service.ExecStart = pkgs.writeShellScript "flake-update" ''
    send_notification() {
      echo "$1: $2"
      ${lib.getExe' pkgs.dbus "dbus-send"} --system / net.nuetzlich.SystemNotifications.Notify \
        "string:$1" "string:$2"
    }

    git="${lib.getExe pkgs.git}"
    nix="${lib.getExe pkgs.nix}"

    if [[ "$(( 10#$(date '+%s') - $($nix eval --json /etc/nixos#nixosConfigurations.rotkehlchen._module.specialArgs.inputs.nixpkgs.lastModified) ))" -lt 432000 ]]; then
      send_notification 'flake update failed' 'inputs too recent'
      exit
    fi

    cd /etc/nixos

    if [[ "$($git rev-parse --abbrev-ref HEAD)" != 'main' ]]; then
      send_notification 'flake update failed' 'wrong branch checked out'
      exit
    fi

    $nix flake update --commit-lock-file
    $git push
    send_notification 'nixos config' 'flake inputs updated'
  '';

  systemd.user.timers.flake-update = {
    Install.WantedBy = [ "timers.target" ];
    Timer = {
      OnCalendar = "Sat *-*-* 00:00:00";
      Persistent = true;
    };
  };

}
