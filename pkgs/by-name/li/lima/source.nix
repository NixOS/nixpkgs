{
  lib,
  fetchFromGitHub,
}:

let
  version = "2.3.2";
in
{
  inherit version;

  src = fetchFromGitHub {
    owner = "lima-vm";
    repo = "lima";
    tag = "v${version}";
    hash = "sha256-FCNfKlZYmXJRaIKSLBW4Ts0Gyc3M6IpVcwqEkd9VWDQ=";
  };

  vendorHash = "sha256-jBjw8TXWft4xSbWvU37c51GP/x2cVpiMwR74G7R8rc0=";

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
