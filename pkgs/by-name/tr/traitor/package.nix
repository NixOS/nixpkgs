{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "traitor";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "liamg";
    repo = "traitor";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-h9KliSMFBg2Cx3hMAnyuSJLvFNUG0AGjEkfWFMgv5cw=";
  };

  vendorHash = null;

  meta = {
    description = "Automatic Linux privilege escalation";
    longDescription = ''
      Automatically exploit low-hanging fruit to pop a root shell. Traitor packages
      up a bunch of methods to exploit local misconfigurations and vulnerabilities
      (including most of GTFOBins) in order to pop a root shell.
    '';
    homepage = "https://github.com/liamg/traitor";
    platforms = lib.platforms.linux;
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
