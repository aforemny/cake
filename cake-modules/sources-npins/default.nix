{ root, ... }:
{
  _cake.nixosConfigurations.specialArgs.sources = import "${root}/npins";
}
