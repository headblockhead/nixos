{ pkgs, lib, ... }:
{
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  programs.git.config = {
    commit.gpgsign = true;
    gpg.program = lib.getExe pkgs.gnupg;
    tag.gpgsign = true;
  };
}
