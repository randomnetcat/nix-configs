{ config, lib, pkgs, ... }:

{
  imports = [
    ../nginx.nix
    ./common.nix
  ];

  config = {
    services.mastodon.package = lib.mkIf (lib.versionOlder pkgs.mastodon.version "4.7.7") (pkgs.mastodon.override {
      srcOverride = pkgs.fetchFromGitHub {
        owner = "mastodon";
        repo = "mastodon";
        rev = "v4.7.7";
        hash = "sha256-sDTQCPQbQM7HL7Xny6eF7Q66TWm6VMctrvBE6iU235c=";
        passthru = {
          version = "4.7.7";
          inherit (pkgs.mastodon.src.passthru) yarnHash yarnMissingHashes;
        };
      };
    });

    randomcat.services.mastodon = {
      enable = true;
      webDomain = "mastodon.randomcat.org";
      localDomain = "randomcat.org";

      smtp.passwordEncryptedCredFile = ../secrets/mastodon-smtp-pass;

      objectStorage = {
        enable = true;

        aliasHost = "mastodon-files.internetcat.org";
        bucketName = "randomcat-mastodon-personal";
        bucketRegion = "us-east-005";
        bucketHostname = "s3.us-east-005.backblazeb2.com";
        bucketEndpoint = "https://s3.us-east-005.backblazeb2.com";
        encryptedCredFile = ../secrets/mastodon-object-storage-keys;
      };
    };
  };
}
