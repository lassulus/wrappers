{
  config,
  lib,
  wlib,
  ...
}:
let
  cfg = config.settings;
in
{
  _class = "wrapper";
  options = {
    settings = {
      shellAliases = lib.mkOption {
        type = with lib.types; attrsOf str;
        default = { };
        description = "shell aliases (alias -- key=value)";
      };

      integrations = {
        oh-my-posh = {
          enable = lib.mkEnableOption "oh-my-posh";
          package = lib.mkOption {
            type = lib.types.package;
            default = config.pkgs.oh-my-posh;
          };
        };
        direnv = {
          enable = lib.mkEnableOption "direnv";
          package = lib.mkOption {
            type = lib.types.package;
            default = config.pkgs.direnv;
          };
        };
      };

      history = {
        append = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "append history for every new session instead of replacing it";
        };
      };
    };
}
