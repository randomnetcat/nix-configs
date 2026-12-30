{ config, lib, pkgs, ... }:

{
  config = {
    services.prometheus.exporters.mail-tlsa-check = {
      enable = true;
 
      package = pkgs.mail-tlsa-check-exporter.overrideAttrs (old: {
        src = pkgs.fetchFromGitHub {
          owner = "randomnetcat";
          repo = "mail-tlsa-check-exporter";
          rev = "1f1849db4f6cb8b764bd642986d0e5c65a8d04e9";
          sha256 = "JBQNxopRMqdqgxLmKvp863KcUnxKIeF6b4GBVD38Ekg=";
        };
      });

      settings.tlsa.record = "_25._tcp.mail.unspecified.systems";

      settings.imap = {
        hostname = "mail.unspecified.systems";
        port = 143;
      };

      settings.smtp = {
        hostname = "mail.unspecified.systems";
        port = 587;
      };
    };

    services.prometheus.scrapeConfigs = [
      {
        job_name = "${config.networking.hostName}_tlsa";

        static_configs = [
          {
            targets = [
              "localhost:${toString config.services.prometheus.exporters.mail-tlsa-check.port}"
            ];

            labels = {
              hostname = config.networking.hostName;
            };
          }
        ];

        metric_relabel_configs = [
          {
            source_labels = ["exported_hostname"];
            target_label = "mail_hostname";
          }

          {
            source_labels = ["exported_hostname"];
            target_label = "exported_hostname";
            replacement = "";
          }
        ];
      }
    ];
  };
}
