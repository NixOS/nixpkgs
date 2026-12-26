{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "aperture";
  version = "0.6.4";

  src = fetchFromGitHub {
    owner = "lightninglabs";
    repo = "aperture";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x9mGOe40jPBnKWaU+T9adfDP4CIoEkQGn++5gIWtK4Y=";
  };

  vendorHash = "sha256-7popjCZqTsWk3VnKv6DFW+Ri7ty3+8MGlI2VuH+eTjw=";

  subPackages = [ "cmd/aperture" ];

  meta = {
    description = "L402 (Lightning HTTP 402) Reverse Proxy";
    homepage = "https://github.com/lightninglabs/aperture";
    changelog = "https://github.com/lightninglabs/aperture/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      sputn1ck
      HannahMR
    ];
    mainProgram = "aperture";
  };
})
