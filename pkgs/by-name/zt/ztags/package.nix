{
  lib,
  stdenv,
  fetchFromCodeberg,
  zig_0_17,
}:

let
  zig = zig_0_17;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ztags";
  version = "1.0.3";

  src = fetchFromCodeberg {
    owner = "gpanders";
    repo = "ztags";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HA42tqP7pPPkAXioz2xMW/02YY+w/9t8d6wYAIeAA+o=";
  };

  zigDeps = zig.fetchDeps {
    inherit (finalAttrs) src pname version;
    hash = "sha256-hq4l2fYQSdC98/uMsUOpPPGXJH6Y4uZ5ahlhtF6Sgtw=";
  };

  postConfigure = ''
    ln -s ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  nativeBuildInputs = [ zig ];

  meta = {
    description = "Generate tags files for Zig projects";
    homepage = "https://codeberg.org/gpanders/ztags";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "ztags";
    inherit (zig.meta) platforms;
  };
})
