{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  options = { };
  disabledModules = [ ];
  imports = [
    inputs.umbriel.nixosModules.default
  ];
  config = {
    home-manager.sharedModules = [ inputs.umbriel.homeModules.default ];
    programs.umbriel = {
      enable = true;
    };
  };
  meta = { };
}
