{
  writeShellApplication,
}:
writeShellApplication {
  name = "cake-eval";
  text = builtins.readFile ./cake-eval.bash;
}
