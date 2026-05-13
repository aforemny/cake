{
  lib,
  writeShellApplication,
  # hooks
  preStart,
}:
writeShellApplication {
  name = "cake-run-vm";
  text = ''
    ${lib.optionalString (preStart != null) ''
      preStart() {
        ${preStart} }''}
    ${builtins.readFile ./cake-run-vm.bash}
  '';
}
