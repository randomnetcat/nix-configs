{ config, lib, pkgs, ... }:

let
  actualCfg = config.services.actual;
  host = "actual-test.unspecified.systems";
in
{
  config = {
    services.actual = {
      enable = true;
    };

    services.nginx.virtualHosts."${host}" = {
      enableACME = true;
      forceSSL = true;

      locations."/" = {
        recommendedProxySettings = true;
        proxyPass = "http://localhost:${toString actualCfg.settings.port}/";

        extraConfig = ''
          proxy_hide_header content-security-policy;
        '';
      };
    };
  };
}
