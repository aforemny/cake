{
  cake-deploy-commands,
  writeShellApplication,
}:
writeShellApplication {
  name = "cake-deploy";
  text = builtins.readFile ./cake-deploy.bash;
  runtimeInputs = [ cake-deploy-commands ];
}
