{
  cake-commands,
  docopts,
  writeShellApplication,
}:
writeShellApplication {
  name = "cake";
  text = builtins.readFile ./cake.bash;
  runtimeInputs = [
    cake-commands
    docopts
  ];
}
