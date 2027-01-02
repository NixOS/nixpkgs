{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sendme";
  version = "0.37.3";

  src = fetchFromGitHub {
    owner = "n0-computer";
    repo = "sendme";
    rev = "v${finalAttrs.version}";
    hash = "sha256-zY4kDPconK8/+RNVRegHTp0zkXnipCjShTNdMEil/3U=";
  };

  cargoHash = "sha256-P5CI1/KUAAcxIU8nbzr03+oM7VfSqfkdnEJsDMnzz3c=";

  # The tests require contacting external servers.
  doCheck = false;

  meta = {
    description = "Tool to send files and directories, based on iroh";
    homepage = "https://iroh.computer/sendme";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = [ ];
    mainProgram = "sendme";
  };
})
