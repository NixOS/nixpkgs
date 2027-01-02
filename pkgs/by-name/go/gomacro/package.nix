{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "gomacro";
  version = "2.7-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "cosmos72";
    repo = "gomacro";
    rev = "866f68373d781a0b66d8e231e54a28efa7908e74";
    hash = "sha256-iL3+bQdgmyCCLJxSQgzkR4pMCakiggNHy8k1k+N2YgM=";
  };

  vendorHash = "sha256-vCW5DedZVSVt/rzTTQ0O5esH5pKLYrjnC2DAMcaEOtA=";

  subPackages = [ "." ];

  meta = {
    description = "Interactive Go interpreter and debugger with generics and macros";
    mainProgram = "gomacro";
    homepage = "https://github.com/cosmos72/gomacro";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ shofius ];
  };
})
