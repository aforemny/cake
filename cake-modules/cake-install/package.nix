{
  nixos-anywhere,
  writeShellApplication,
}:
writeShellApplication {
  name = "cake-install";
  text = builtins.readFile ./cake-install.bash;
  runtimeInputs = [ nixos-anywhere ];
}
