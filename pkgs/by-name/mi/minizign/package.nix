{
  lib,
  stdenv,
  fetchFromGitHub,
  zig_0_17,
  versionCheckHook,
  nix-update-script,
}:

let
  zig = zig_0_17;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "minizign";
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "jedisct1";
    repo = "zig-minisign";
    tag = finalAttrs.version;
    hash = "sha256-k9kzo1khc/Nl2OQ//lG93Ez2iytxPcsPCmUadF7tGis=";
  };

  zigDeps = zig.fetchDeps {
    inherit (finalAttrs) src pname version;
    fetchAll = true;
    hash = "sha256-+Ioz7Hvc9Kiim0WGg1yPwj92z40SQQXemCpkmnHgymQ=";
  };

  postConfigure = ''
    ln -s ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  nativeBuildInputs = [
    zig
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Minisign reimplemented in Zig";
    homepage = "https://github.com/jedisct1/zig-minisign";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ kamadorueda ];
    mainProgram = "minizign";
    inherit (zig.meta) platforms;
  };
})
