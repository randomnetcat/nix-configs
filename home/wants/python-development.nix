{ config, lib, pkgs, ... }:

{
  imports = [
    ./general-development.nix
  ];

  options = { };

  config =
    let
      basePycharm = pkgs.jetbrains.pycharm;

      wrappedPycharm = pkgs.runCommand "pycharm-wrapped" {
        buildInputs = [ pkgs.makeWrapper ];
      } ''
        makeWrapper ${lib.getExe basePycharm} "$out/bin/pycharm" \
          --prefix PATH : ${lib.makeBinPath [
            pkgs.python3
            pkgs.uv
          ]}

        ln -s ${basePycharm}/share "$out/share"
      '';
    in
    {
      home.packages = [
        wrappedPycharm
      ];
    };
}
