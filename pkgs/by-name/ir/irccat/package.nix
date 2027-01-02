{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "irccat";
  version = "0.4.14";

  src = fetchFromGitHub {
    owner = "irccloud";
    repo = "irccat";
    rev = "v${finalAttrs.version}";
    hash = "sha256-osTGztNTzt8UhdMOiY1KYDCdwnNhRwCkZ/QTT6cMnzQ=";
  };

  vendorHash = "sha256-kJpw3OnIZUmEK3Nwo1zhdFaZwkYhWPtXiaqCR094bMQ=";

  meta = {
    homepage = "https://github.com/irccloud/irccat";
    changelog = "https://github.com/irccloud/irccat/releases/tag/v${finalAttrs.version}";
    description = "Send events to IRC channels from scripts and other applications";
    mainProgram = "irccat";
    maintainers = with lib.maintainers; [ qyliss ];
    license = lib.licenses.gpl3Only;
  };
})
