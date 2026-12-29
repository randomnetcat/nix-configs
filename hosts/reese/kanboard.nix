{ config, lib, pkgs, inputs, ... }:

{
  config = {
    services.kanboard = {
      enable = true;
      domain = "bugs.unspecified.systems";

      settings = {
        PLUGINS_DIR = "${pkgs.linkFarm "kanboard-plugins" {
          OAuth2 = "${inputs.kanboard-oauth2}";
        }}";
      };

      nginx = {
        enableACME = true;
        forceSSL = true;
      };
    };
  };
}
