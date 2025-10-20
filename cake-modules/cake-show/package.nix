{
  writeShellApplication,
}:
writeShellApplication {
  name = "cake-show";
  text = builtins.readFile ./cake-show.bash;
}
