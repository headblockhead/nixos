{ pkgs, lib, ... }:
{
  environment.systemPackages = with pkgs; [
    gh
    difftastic
  ];
  programs.git = {
    enable = true;
    prompt.enable = true;
    config = {
      diff.external = "${lib.getExe pkgs.difftastic} --color auto --background dark --display inline";
      init.defaultBranch = "master";
      pull.rebase = true;
      push.autoSetupRemote = true;
      credential = {
        "https://github.com" = {
          helper = "${lib.getExe pkgs.gh} auth git-credential";
        };
        "https://gist.github.com" = {
          helper = "${lib.getExe pkgs.gh} auth git-credential";
        };
      };
    };
  };
}
