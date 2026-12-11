{
  lib,
  fetchFromGitHub,
  buildGoModule,
  autoPatchelfHook,
  chdSupport ? true,
  libchdr,
}:
buildGoModule (finalAttrs: {
  pname = "ps3netsrv-go";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "xakep666";
    repo = finalAttrs.pname;
    tag = "v${finalAttrs.version}";
    hash = "sha256-r5cv8Jdr1oBwo0TsXzTF6+kCVCvmOu2B98xzUiloBVY=";
  };

  vendorHash = "sha256-L3x6fnwmVoqXRleiC1P2pVAJYdRvWoGbp3PrqRyWHrw=";

  subPackages = [ "cmd/ps3netsrv-go" ];

  nativeBuildInputs = [ autoPatchelfHook ];

  runtimeDependencies = lib.optional chdSupport libchdr;

  __structuredAttrs = true;

  meta = {
    description = "Alternative ps3netsrv implementation for installing games over network";
    mainProgram = finalAttrs.pname;
    homepage = "https://github.com/xakep666/${finalAttrs.pname}";
    changelog = "https://github.com/xakep666/${finalAttrs.pname}/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
