{
  writeShellApplication,
}:
writeShellApplication {
  name = "cake-build";
  text = builtins.readFile ./cake-build.bash;
}
