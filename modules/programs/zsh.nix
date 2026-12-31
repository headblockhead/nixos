{
  lib,
  options,
  accounts,
  pkgs,
  ...
}:
{
  systemd.tmpfiles.rules = builtins.attrValues (
    builtins.mapAttrs (n: v: "f /home/${n}/.zprofile") accounts
  );

  users.defaultUserShell = pkgs.zsh;

  programs.zsh = {
    enable = true;
    histSize = 10000;
    histFile = ".local/state/zsh/history";
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    ohMyZsh = {
      enable = true;
      plugins = [ "git" ];
    };
    interactiveShellInit = ''
      source ${./custom.zsh-theme}
    '';
    shellAliases = {
      q = "exit";
      c = "clear";
      ls = "ls --color=tty -A";
    };
  };

  environment = lib.optionalAttrs (options.environment ? persistence) {
    persistence."/persist".users = builtins.mapAttrs (n: v: {
      directories = [ ".local/state/zsh" ];
    }) accounts;
  };
}
