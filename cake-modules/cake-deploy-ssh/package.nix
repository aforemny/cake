{
  lib,
  openssh,
  writeShellApplication,
  # hooks
  postCopyClosure,
}:
writeShellApplication {
  name = "cake-deploy-ssh";
  text = ''
    ${lib.optionalString (postCopyClosure != null) ''
      postCopyClosure() {
        ${postCopyClosure} }''}
    ${builtins.readFile ./cake-deploy-ssh.bash}
  '';
  runtimeInputs = [ openssh ];
}
