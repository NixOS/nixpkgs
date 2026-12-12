{
  lib,
  fetchFromGitHub,
}:

let
  version = "2.3.1";
in
{
  inherit version;

  src = fetchFromGitHub {
    owner = "lima-vm";
    repo = "lima";
    tag = "v${version}";
    hash = "sha256-dJkC78hI5yEP2iFmgymINIW/H8desKLSVAo0D3Iy8Bc=";
  };

  vendorHash = "sha256-+GxnEeXxPessXyYPTgDdR1rTM85opfPFuEH2BHD9dmI=";

  meta = {
    homepage = "https://github.com/lima-vm/lima";
    changelog = "https://github.com/lima-vm/lima/releases/tag/v${version}";
    knownVulnerabilities = lib.optional (lib.versionOlder version "2") "Lima version ${version} is EOL. See https://lima-vm.io/docs/releases/.";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      anhduy
    ];
  };
}
