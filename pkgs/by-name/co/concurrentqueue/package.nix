{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "concurrentqueue";
  version = "1.0.5";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "cameron314";
    repo = "concurrentqueue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8O+oSnMGA6LmwXPR54yAYKFqiv20lWBd7dXL7dA/+Gg=";
  };

  nativeBuildInputs = [ cmake ];

  # The source already has a build/ directory with its own test makefile
  cmakeBuildDir = "cmake-build";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast multi-producer, multi-consumer lock-free concurrent queue for C++11";
    homepage = "https://github.com/cameron314/concurrentqueue";
    changelog = "https://github.com/cameron314/concurrentqueue/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      bsd2
      boost
    ];
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.all;
  };
})
