{
  lib,
  nixos-anywhere,
  writeShellApplication,
  # hooks
  preInstall,
}:
writeShellApplication {
  name = "cake-install";
  text = ''
    ${lib.optionalString (preInstall != null) ''
      preInstall() {
        ${preInstall} }''}
    ${builtins.readFile ./cake-install.bash}
  '';
  runtimeInputs = [ nixos-anywhere ];
}
