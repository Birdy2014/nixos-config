{ config, ... }:

{
  services.crowdsec = {
    enable = true;
    autoUpdateService = true;

    readOnlyPaths = [ "/var/log/nginx" ];
    extraGroups = [ "nginx" ];

    hub.collections = [
      "crowdsecurity/linux"
      "crowdsecurity/nginx"
      "crowdsecurity/auditd"
    ];

    settings = {
      acquisitions = [
        {
          source = "journalctl";
          journalctl_filter = [
            "_SYSTEMD_UNIT=sshd.service"
          ];
          labels = {
            type = "syslog";
          };
        }

        {
          source = "file";
          filenames = [
            "/var/log/nginx/*.log"
          ];
          labels = {
            type = "nginx";
          };
        }

        {
          source = "file";
          filenames = [
            "/var/log/audit/audit.log*"
          ];
          labels.type = "auditd";
        }
      ];

      profiles = [
        {
          name = "pid_alert";
          filters = [ "Alert.GetScope() == 'pid'" ];
          decisions = [ ];
          notifications = [ "ntfy-auditd" ];
          on_success = "break";
        }
      ];
    };
  };

  sops.templates."crowdsec-notification-ntfy-auditd" = {
    path = "/etc/crowdsec/notifications/ntfy-auditd.yaml";
    owner = config.services.crowdsec.user;
    group = config.services.crowdsec.group;
    mode = "0600";
    restartUnits = [ "crowdsec.service" ];
    content = ''
      type: http
      name: ntfy-auditd
      log_level: info

      url: https://ntfy.mvogel.dev/monitoring
      method: POST

      headers:
        Authorization: Bearer ${config.sops.placeholder.ntfy-sender-token}
        Title: "CrowdSec auditd alert"
        Priority: high
        Tags: warning,shield
        Content-Type: text/plain

      format: |
        {{ range . -}}
        {{$alert := . }}
        *{{$alert.Scenario}}*
        {{ range .Events }}
        `{{.GetMeta "exe"}}` invoked by parent process `{{.GetMeta "parent_progname"}}` (uid={{.GetMeta "uid"}})
        {{ end -}}
        {{- end }}
    '';
  };

  services.crowdsec-firewall-bouncer.enable = true;

  security.audit = {
    enable = true;

    rules = [
      "-a exit,always -F arch=b64 -S execve"
      "-a exit,always -F arch=b32 -S execve"
    ];
  };

  security.auditd = {
    enable = true;

    settings = {
      log_file = "/var/log/audit/audit.log";
      log_format = "raw";

      log_group = config.services.crowdsec.group;

      max_log_file = 50;
      max_log_file_action = "rotate";
      num_logs = 5;
    };
  };
}
