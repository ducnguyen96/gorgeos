{
  config,
  lib,
  ...
}: {
  options.gorgeos.displays = lib.mkOption {
    description = "Ordered desktop outputs; the first output receives odd workspaces.";
    default = [];
    type = lib.types.listOf (lib.types.submodule {
      options = {
        output = lib.mkOption {
          type = lib.types.str;
          description = "Connector name.";
        };
        mode = lib.mkOption {
          type = lib.types.str;
          default = "preferred";
        };
        position = lib.mkOption {
          type = lib.types.str;
          default = "auto";
        };
        scale = lib.mkOption {
          type = lib.types.ints.positive;
          default = 1;
        };
        internal = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Disable this output when the laptop lid closes.";
        };
      };
    });
  };
  config.assertions = [
    {
      assertion = config.gorgeos.displays != [];
      message = "Desktop hosts must configure at least one gorgeos.displays entry.";
    }
    {
      assertion = let names = map (d: d.output) config.gorgeos.displays; in builtins.length names == builtins.length (lib.unique names);
      message = "Display connector names must be unique.";
    }
  ];
}
