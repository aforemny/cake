{
  openssh,
  writeShellApplication,
}:
writeShellApplication {
  name = "cake-deploy-ssh";
  text = builtins.readFile ./cake-deploy-ssh.bash;
  runtimeInputs = [ openssh ];
}
