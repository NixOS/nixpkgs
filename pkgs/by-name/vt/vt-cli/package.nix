{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "vt-cli";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "VirusTotal";
    repo = "vt-cli";
    tag = finalAttrs.version;
    hash = "sha256-ayurcup+2QS1viLomGcvwVZIDM1PkBssfAMRItalEDo=";
  };

  vendorHash = "sha256-3YhR4FMdtme7T7H9Q/5h7FU7Yp49aagLA2uAXXMzbLo=";

  ldflags = [ "-X github.com/VirusTotal/vt-cli/cmd.Version=${finalAttrs.version}" ];

  subPackages = [ "vt" ];

  meta = {
    description = "VirusTotal Command Line Interface";
    homepage = "https://github.com/VirusTotal/vt-cli";
    changelog = "https://github.com/VirusTotal/vt-cli/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "vt";
    maintainers = [ ];
  };
})
