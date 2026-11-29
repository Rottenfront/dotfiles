{ pkgs, ... }:

{
  # Fish initialization lives in the manually linked fish/config.fish.
  home.packages = [ pkgs.zoxide ];
}
