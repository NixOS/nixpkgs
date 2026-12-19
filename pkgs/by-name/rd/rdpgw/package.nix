{
  lib,
  buildGoModule,
  fetchFromGitHub,
  pam,
  pkg-config,
}:

buildGoModule (finalAttrs: {
  pname = "rdpgw";
  version = "3.1.0";

  src = fetchFromGitHub {
    owner = "bolkedebruin";
    repo = "rdpgw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oVnrIKwpuT/k0iEPA+Sut3irAFWk73n8C0+JW/QvfIk=";
  };

  vendorHash = "sha256-TFNr6ssHc00EL95hRJbsKpKTfWhW05h1dXtS1hEqB/I=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ pam ];

  ldflags = [ "-s" ];

  meta = {
    description = "Remote Desktop Gateway";
    homepage = "https://github.com/bolkedebruin/rdpgw";
    changelog = "https://github.com/bolkedebruin/rdpgw/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "rdpgw";
  };
})
