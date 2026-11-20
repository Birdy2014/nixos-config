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
          name = "default_ip_remediation";
          filters = [ "Alert.Remediation == true && Alert.GetScope() == 'Ip'" ];
          decisions = [
            {
              type = "ban";
              duration = "4h";
            }
          ];
          notifications = [ "ntfy" ];
          on_success = "break";
        }
        {
          name = "default_range_remediation";
          filters = [ "Alert.Remediation == true && Alert.GetScope() == 'Range'" ];
          decisions = [
            {
              type = "ban";
              duration = "4h";
            }
          ];
          notifications = [ "ntfy" ];
          on_success = "break";
        }
      ];
    };
  };

  sops.templates."crowdsec-ntfy-notification" = {
    path = "/etc/crowdsec/notifications/ntfy.yaml";
    owner = config.services.crowdsec.user;
    group = config.services.crowdsec.group;
    mode = "0600";
    restartUnits = [ "crowdsec.service" ];
    content = ''
      type: http
      name: ntfy
      log_level: info

      url: https://ntfy.mvogel.dev/monitoring
      method: POST

      headers:
        Authorization: Bearer ${config.sops.placeholder.ntfy-sender-token}
        Title: "CrowdSec alert"
        Priority: high
        Tags: warning,shield
        Content-Type: text/plain

      format: |-
        {{- range . }}
        Scenario: {{ .Scenario }}
        {{ .Message }}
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
