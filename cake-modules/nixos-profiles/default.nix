{ lib, self, ... }:
{
  options.nixosProfiles = lib.mkOption {
    type = lib.types.attrsOf lib.types.raw;
    default = { };
  };
  config._cake.show.nixosProfiles = lib.attrNames self.nixosProfiles;
}
