{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "livekit";
  version = "1.14.1";

  src = fetchFromGitHub {
    owner = "livekit";
    repo = "livekit";
    rev = "v${finalAttrs.version}";
    hash = "sha256-SyrFOr1cy+d5JTgPfxPlt2It/OqQuEtV40Qd+LUWwF8=";
  };

  vendorHash = "sha256-4GoEE1NUD7e7P1MpO4VPUXTsAhJ1TdmK+DVJiI/GgPU=";

  subPackages = [ "cmd/server" ];

  postInstall = ''
    mv $out/bin/server $out/bin/livekit-server
  '';

  passthru.tests = nixosTests.livekit;

  meta = {
    description = "End-to-end stack for WebRTC. SFU media server and SDKs";
    homepage = "https://livekit.io/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      mgdelacroix
      liamthexpl0rer
    ];
    mainProgram = "livekit-server";
  };
})
