{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "panicparse";
  version = "2.6.0";

  src = fetchFromGitHub {
    owner = "maruel";
    repo = "panicparse";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-PIGnMOG3e2hVzitVOv5L0MGA2TKIBeQHait1d6APSOo=";
  };

  vendorHash = "sha256-WICtBWNtfOE9s3CFk7ZLqioXKYZ634GS/kv+MWE3q3A=";

  subPackages = [ "." ];

  meta = {
    description = "Crash your app in style (Golang)";
    homepage = "https://github.com/maruel/panicparse";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kamadorueda ];
    mainProgram = "panicparse";
  };
})
