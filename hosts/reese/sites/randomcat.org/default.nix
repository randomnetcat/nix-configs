{ config, lib, pkgs, inputs, ... }:

let
  proxyRawGithub' = { path, contentType ? null }: {
    recommendedProxySettings = false;

    extraConfig = ''
      resolver 127.0.0.53 valid=30s;
      set $backend raw.githubusercontent.com;
      proxy_pass https://$backend/${path};

      proxy_set_header Host "raw.githubusercontent.com";

      ${lib.optionalString (contentType != null) ''
        proxy_hide_header Content-Type;
        add_header Content-Type "${contentType}";
      ''}
    '';
  };

  proxyRawGithub = path: proxyRawGithub' { inherit path; };
in
{
  imports = [
    ./public.nix
  ];

  config = {
    services.nginx.virtualHosts."randomcat.org" = {
      default = true;

      forceSSL = true;
      enableACME = true;

      # locations."=/" = {
      #   alias = "${./webroot}/index.html";
      # };

      extraConfig = ''
        rewrite "^/cpp_initialization(|/.*)$" "/cpp-initialization$1" redirect;
        rewrite "^/cpp-initialization/initialization.(svg|png)$" "/cpp-initialization/std-2020/initialization.$1" redirect;
        rewrite "^/cpp-initialization/std-latest(|/.*)$" "/cpp-initialization/std-2023$1" redirect;
      '';

      locations."/" = {
        alias = "${./webroot}/";
        tryFiles = "$uri $uri.html $uri/index.html =404";

        extraConfig = ''
          rewrite "^/(.*)/$" "/$1";
        '';
      };

      locations."= /cpp-initialization/std-2020/initialization.png" = proxyRawGithub "randomnetcat/cpp_initialization/gh-pages/std-2020/initialization.png";
      locations."= /cpp-initialization/std-2020/initialization.svg" = proxyRawGithub "randomnetcat/cpp_initialization/gh-pages/std-2020/initialization.svg";

      locations."= /cpp-initialization/std-2023/initialization.png" = proxyRawGithub "randomnetcat/cpp_initialization/gh-pages/std-2023/initialization.png";
      locations."= /cpp-initialization/std-2023/initialization.svg" = proxyRawGithub "randomnetcat/cpp_initialization/gh-pages/std-2023/initialization.svg";

      locations."/agora-historical-proposals/" = proxyRawGithub "randomnetcat/agora-historical-proposals/gh-pages/";
      locations."= /agora-historical-proposals/".return = "307 https://github.com/randomnetcat/agora-historical-proposals";

      locations."= /cpp_next/specification/launder_arrays" = proxyRawGithub' {
        path = "randomnetcat/cpp_next/refs/heads/gh-pages/specification/launder_arrays.html";
        contentType = "text/html";
      };

      locations."= /cpp_next/specification/launder_arrays.html".return = "308 /cpp_next/specification/launder_arrays";

      locations."= /assessor-thesis".return = "308 /assessor-thesis/";

      locations."/assessor-thesis/" = {
        # Trailing / is necessary
        alias = "${inputs.assessor-thesis.packages.${pkgs.buildPlatform.system}.site}/";
        index = "index.html";
      };

      locations."/assessor-thesis/statistics/" = {
        # Trailing / is necessary
        alias = "${inputs.assessor-thesis.packages.${pkgs.buildPlatform.system}.site}/statistics/";

        extraConfig = ''
          autoindex on;
        '';
      };

      locations."= /cases" = {
        # Use rewrite to ensure query arguments are preserved.
        extraConfig = ''
          rewrite "^/cases$" "https://agoranomic.org/cases/";
        '';
      };

      locations."/cases/" = {
        # Use rewrite to ensure query arguments are preserved.
        extraConfig = ''
          rewrite "^/cases/(.*)$" "https://agoranomic.org/cases/$1";
        '';
      };
    };
  };
}
