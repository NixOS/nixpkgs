{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "entt";
  version = "4.0.0";

  src = fetchFromGitHub {
    owner = "skypjack";
    repo = "entt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+sIe2zn2uY/BHB+KIuJ5+1fa8qDjDnsnLBWk14WuUT0=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeBool "ENTT_INSTALL" true)
  ];

  meta = {
    description = "Header-only library for game programming and much more written in modern C++";
    homepage = "https://github.com/skypjack/entt";
    changelog = "https://github.com/skypjack/entt/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iamanaws ];
    platforms = lib.platforms.all;
  };
})
