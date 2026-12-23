{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage (finalAttrs: {
  pname = "whistle";
  version = "2.10.16";

  src = fetchFromGitHub {
    owner = "avwo";
    repo = "whistle";
    tag = "v${finalAttrs.version}";
    hash = "sha256-t7t3D/31tAU+f7X29MzXh6oj0eG/XLuGUwQ7LT/vPpw=";
  };

  npmDepsHash = "sha256-ajP9leQS6eVsuTpXLfzVMS1g0g6ifKrSl9BeirxmACU=";

  dontNpmBuild = true;

  meta = {
    description = "HTTP, HTTP2, HTTPS, Websocket debugging proxy";
    homepage = "https://github.com/avwo/whistle";
    changelog = "https://github.com/avwo/whistle/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ VZstless ];
    mainProgram = "whistle";
  };
})
