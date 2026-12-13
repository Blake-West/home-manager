{ pkgs, ... }:
{
  # neovim itself is nix-managed; the config is NOT. ~/.config/nvim is a live
  # git checkout (Blake-West/nvim) so lazy.nvim keeps managing plugins and
  # lazy-lock.json stays mutable (:Lazy update works in place).
  home.packages = [ pkgs.neovim ];
}
