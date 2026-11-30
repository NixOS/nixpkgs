{
  lib,
  stdenv,
  fetchFromGitHub,
  zig_0_16,
}:

let
  zig = zig_0_16;
in
stdenv.mkDerivation (finalAttrs: {
  # fast-cli existed, was removed as noted in aliases.nix on 2025-11-17. Consider to rename this package after 1 to 2 releases of nixos
  pname = "fast-cli-zig";
  version = "0.3.10";

  src = fetchFromGitHub {
    owner = "mikkelam";
    repo = "fast-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lAf/se8XpRAdEMLz7EkGhUB2u1zcPknuIrVbu9O/67Q=";
  };

  zigDeps = zig.fetchDeps {
    inherit (finalAttrs) src pname version;
    hash = "sha256-6DJn5XwbgqZvs+dUsp5fJLQQaaW3mA2L1PzKQTQQQgs=";
  };

  nativeBuildInputs = [ zig ];

  postConfigure = ''
    ln -s ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  doCheck = true;
  # Tests create a local http server to check the latency functionality
  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Command line version of fast.com in ~1.2 MB";
    homepage = "https://github.com/mikkelam/fast-cli";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dwt ];
    mainProgram = "fast-cli";
    inherit (zig.meta) platforms;
  };
})
