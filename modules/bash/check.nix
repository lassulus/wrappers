{ pkgs, self }:
let
  bashWrapped =
    (self.wrapperModules.bash.apply {
      inherit pkgs;
      settings = {
        shellAliases = {
          nvim = "nix run ~/nixos-config";
          hdon = "hyprctl dispatch dpms on";
          ls = "eza --icons";
        };
        history = {
          append = true;
          expanded = true;
          ignoreSpace = true;
          saveNoDups = true;
          ignoreDups = true;
        };
      };
      extraRC = ''
        export BASH_TEST_MARKER="rc-loaded"
        shopt -s histappend
        alias hello='echo hi'
        myfunc() { echo "func-ok" }
      '';
    }).wrapper;
in
pkgs.runCommand "bash-test" { } ''
''
