inputs: top: {
  ash =
    {
      ...
    }:
    {
      imports = [
        inputs.homebase.homeModules.default
        inputs.homedesk.homeModules.default

        inputs.nix-index-database.homeModules.nix-index
        inputs.agenix.homeManagerModules.age

        ./hm/shared.nix
        # TODO :: per-machine homeconfig
        # ./hm/${machine}.nix
      ];
      config = {

      };
    };
}
