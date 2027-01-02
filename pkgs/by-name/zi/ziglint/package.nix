{
  lib,
  stdenv,
  fetchFromGitHub,
  zig_0_17,
  versionCheckHook,
}:

let
  zig = zig_0_17;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ziglint";
  version = "0.11.1";

  src = fetchFromGitHub {
    owner = "baskingspot";
    repo = "ziglint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u0uTOUTCpZr4YkZ98tMIhEGA9Oc7y2Q1UWpn7euA/QM=";
  };

  zigDeps = zig.fetchDeps {
    inherit (finalAttrs) pname version src;
    fetchAll = true;
    hash = "sha256-etfBzB+qTElS7HicVeTLUFoJ0dWnl8YHcY9F3bzMp/4=";
  };

  postConfigure = ''
    ln -s ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  zigBuildFlags = [ "-Dversion=${finalAttrs.version}" ];

  nativeBuildInputs = [ zig ];

  strictDeps = true;

  __structuredAttrs = true;

  doCheck = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    homepage = "https://github.com/baskingspot/ziglint";
    description = "Linter for Zig source code";
    changelog = "https://github.com/baskingspot/ziglint/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ xqtc161 ];
    mainProgram = "ziglint";
    inherit (zig.meta) platforms;
  };
})
