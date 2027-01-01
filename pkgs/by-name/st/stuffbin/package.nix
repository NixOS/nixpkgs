{
  lib,
  buildGo126Module,
  fetchFromGitHub,
}:
buildGo126Module (finalAttrs: {
  pname = "stuffbin";
  version = "1.4.0";

  vendorHash = null;

  src = fetchFromGitHub {
    owner = "knadh";
    repo = "stuffbin";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-ZxdvvzCaxlhBoC514/27dNk9Usb8va0mdDCO9CaX0nE=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  meta = {
    description = "Compress and embed static files and assets into Go binaries and access them with a virtual file system in production";
    homepage = "https://github.com/knadh/stuffbin";
    changelog = "https://github.com/knadh/stuffbin/releases/tag/v${finalAttrs.version}";
    maintainers = [ ];
    license = lib.licenses.mit;
  };
})
