{
  lib,
  buildGoModule,
  fetchFromGitHub,
  pam,
  pkg-config,
}:

buildGoModule (finalAttrs: {
  pname = "rdpgw";
  version = "3.2.1";

  src = fetchFromGitHub {
    owner = "bolkedebruin";
    repo = "rdpgw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iFm289amiEXOUdsZUWoXeUzqJ/tKItLNDYPBprtI/MI=";
  };

  vendorHash = "sha256-VxAdNtLNB0YE2fgFgTwiiv1JEXv6WBLrAAG0Olq31yI=";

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
