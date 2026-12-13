{ ... }:
{
  home.username = "bwest";
  home.homeDirectory = "/home/bwest";
  home.stateVersion = "25.05";

  programs.home-manager.enable = true;

  # Non-NixOS Ubuntu under WSL. No nixGL/ghostty here: GPU comes from WSLg.
  targets.genericLinux.enable = true;
}
