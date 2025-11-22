{
  writeShellApplication,
}:
writeShellApplication {
  name = "cake-repl";
  text = builtins.readFile ./cake-repl.bash;
}
