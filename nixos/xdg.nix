{
  pkgs,
  ...
}:
{
  config = {
    xdg = {
      terminal-exec = {
        enable = true;
        settings = {
          default = [
            "Alacritty.desktop"
          ];
        };
      };
      sounds.enable = true;
      portal = {
        enable = true;
        xdgOpenUsePortal = true;
      };
      # portal - see nixos/system/display
    };
  };
  meta = { };
}
