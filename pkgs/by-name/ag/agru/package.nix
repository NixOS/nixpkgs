{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "agru";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "etkecc";
    repo = "agru";
    rev = "v${finalAttrs.version}";
    hash = "sha256-WIEw4d1WnH8XNfNhSktEJsZ8DcQoK9yhzTwEoXK6qPI=";
  };

  vendorHash = null;

  __structuredAttrs = true;

  meta = {
    description = "Faster ansible-galaxy substitute";
    homepage = "github.com/etkecc/";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [ jackoe ];
    mainProgram = "agru";
  };
})
