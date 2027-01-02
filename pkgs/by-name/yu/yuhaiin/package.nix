{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "yuhaiin";
  version = "0.3.8";

  src = fetchFromGitHub {
    owner = "yuhaiin";
    repo = "yuhaiin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9vrq2qKbBLObANzVWrP73BuhQdY0JSEdPci420lj3Fg=";
  };

  vendorHash = "sha256-FSm/oG0XkTqx93DrtVKoJAmIlkHNXEG20IanXuMxBgw=";

  subPackages = [ "cmd/yuhaiin" ];

  ldflags =
    let
      # https://github.com/yuhaiin/yuhaiin/blob/dbbcd93c3dce141a3323e03043d5d0eabe7252d1/makefile#L1
      module = "github.com/Asutorufa/yuhaiin/internal";
    in
    [
      "-s"
      "-w"
      # pkg/net/proxy/websocket/x uses //go:linkname to access net/http.putBufioWriter,
      # which Go 1.23+ restricts without a matching linkname on the stdlib side.
      "-checklinkname=0"
      "-X ${module}/version.Version=v${finalAttrs.version}"
      "-X ${module}/version.GitCommit=${finalAttrs.src.rev}"
      "-X ${module}/version.BuildDate=unknown"
    ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Proxy kit for Linux/Windows/MacOS";
    homepage = "https://github.com/yuhaiin/yuhaiin";
    changelog = "https://github.com/yuhaiin/yuhaiin/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ oluceps ];
    mainProgram = "yuhaiin";
  };
})
