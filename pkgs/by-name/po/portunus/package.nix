{
  lib,
  buildGoModule,
  fetchFromGitHub,
  fetchpatch,
  libxcrypt,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "portunus";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "majewsky";
    repo = "portunus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PvsqI0kwO0pA2xOouI3DmhwzDCrtyBXCBXyWDy4bEmI=";
  };

  patches = [
    # fix Go 1.27 compatibility
    # loosely based on https://github.com/majewsky/portunus/commit/2b817f8accba569096973caef6e6ea40ba809a6e
    ./go-1.27-compatibility.diff
  ];

  vendorHash = null;

  buildInputs = [ libxcrypt ];

  passthru.tests = { inherit (nixosTests) portunus; };

  meta = {
    description = "Self-contained user/group management and authentication service";
    homepage = "https://github.com/majewsky/portunus";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      majewsky
      SuperSandro2000
    ];
  };
})
