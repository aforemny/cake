{
  cake-commands,
  docopts,
  replaceVars,
  writeShellApplication,
}:
writeShellApplication {
  name = "cake";
  text = builtins.readFile (
    replaceVars ./cake.bash {
      #lib = ./lib.nix;
    }
  );
  runtimeInputs = [
    cake-commands
    docopts
  ];
}
