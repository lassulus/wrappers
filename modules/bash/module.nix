{
  config,
  lib,
  wlib,
  ...
}:
let
  cfg = config.settings;
  histControl = lib.concatStringsSep ":" (
    lib.unique (
      lib.optional cfg.history.ignoreSpace "ignorespace"
      ++ lib.optional cfg.history.ignoreAllDups "ignoredups:erasedups"
      ++ lib.optional cfg.history.ignoreDups "ignoredups"
      ++ lib.optional cfg.history.saveNoDups "erasedups"
    )
  );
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
        file = lib.mkOption {
          type = lib.types.str;
          default = "$HOME/.bash_history";
          description = "location to save the history";
        };
        expanded = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "save timestamps with history";
        };
        share = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "share history between sessions";
        };
        save = lib.mkOption {
          type = lib.types.int;
          default = cfg.history.size;
          description = "the number of history lines to save";
        };
        size = lib.mkOption {
          type = lib.types.int;
          default = 10000;
          description = "the number of lines to keep";
        };
        expireDupsFirst = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "remove duplicates in the history first to make room for new commands";
        };
        ignoreAllDups = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "if you run the same command twice, the newer replaces the old one in history, even if its a different output";
        };
        ignoreDups = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "if you run the same command twice, the newer replaces the old one in history, only if it's the same output";
        };
        ignoreSpace = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "a command is not added to history if a space preceeds it";
        };
        saveNoDups = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "don't write duplicates into the history file.";
        };
      };
    };

    extraRC = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "extra stuff to put in .zshrc, gets appended *after* all of the options";
    };

    # Generate this if you need a file read by non-interactibe shells, the config.env.BASH_ENV points to it
    # ".bashNonInt" = lib.mkOption {
    #   type = wlib.types.file config.pkgsl
    #   defaul.content = builtins.concatStringsSep "\n" [
    #
    #   ];
    # };

    ".bashrc" =
      let
        ing = cfg.integrations;
      in
      lib.mkOption {
        type = wlib.types.file config.pkgs;
        default.content = builtins.concatStringsSep "\n" [

          "# Aliases"

          (lib.concatMapAttrsStringSep "\n" (
            k: v: ''alias -- ${k}="${lib.escapeShellArg v}"''
          ) cfg.shellAliases)

          "# Integrations"

          (lib.optionalString ing.oh-my-posh.enable ''eval "$(oh-my-posh init bash)"'')
          (lib.optionalString ing.direnv.enable ''eval "$(direnv hook bash)"'')

          "# History"

          "HISTSIZE=${toString cfg.history.size}"
          "HISTFILESIZE=${toString cfg.history.save}"
          "HISTFILE=${toString cfg.history.file}"

          (lib.optionalString (histControl != "") "export HISTCONTROL=${histControl}")
          (lib.optionalString cfg.history.expanded "export HISTTIMEFORMAT='%F %T '")
          (lib.optionalString cfg.history.append "shopt -s histappend")
          (lib.optionalString cfg.history.share ''export PROMPT_COMMAND="history -a''${PROMPT_COMMAND:+$PROMPT_COMMAND}"'')

          "# Extra Content"

          config.extraRC
        ];
      };
  };

  config = {
    package = config.pkgs.bashInteractive;
    extraPackages =
      let
        ing = cfg.integrations;
      in
      lib.optional ing.oh-my-posh.enable ing.oh-my-posh.package
      ++ lib.optional ing.direnv.enable ing.direnv.package;

    # env.BASH_ENV = toString config.".bashNonInt".path;

    flags."--rcfile" = toString config.".bashrc".path;

    meta.maintainers = [
      {
        name = "quetzal";
        github = "quetzalcoatlerr";
        githubId = 263242150;
      }
    ];
  };
}
