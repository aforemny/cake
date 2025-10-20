{ lib, ... }:
{
  options.overlays = lib.mkOption {
    type = lib.types.attrsOf lib.types.raw;
    default = { };
  };
}
