{
  lib,
  fetchFromGitHub,
  buildNpmPackage,
  makeWrapper,
  nodejs_26,
  callPackage,
}:
buildNpmPackage (finalAttrs: {
  pname = "opengym";
  version = "1.4.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DuarteSantos8";
    repo = "openGym";
    rev = "97f0c91925106f505838e22e7cdc9ce49a323deb";
    hash = "sha256-3Gz9rRiIs0+n/50KBcPR8QYo+kGSwEw+uOG6wNshvnE=";
  };

  sourceRoot = "${finalAttrs.src.name}/api";

  npmDepsHash = "sha256-Z94UYKXog3i+JTxq3Im6mDlC47PVK543c7jxw7TDmBM=";

  nativeBuildInputs = [ makeWrapper ];

  dontNpmBuild = true;

  installPhase = ''
    mkdir -p $out/lib/opengym $out/bin
    cp -r . $out/lib/opengym/

    makeWrapper ${nodejs_26}/bin/node $out/bin/opengym \
      --add-flags "$out/lib/opengym/server.js" \
      --set NODE_ENV production
  '';

  passthru = {
    frontend = callPackage ./frontend.nix {
      inherit (finalAttrs) src version;
    };
    mcp = callPackage ./mcp.nix {
      inherit (finalAttrs) src version;
    };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Self-hosted workout tracker";
    homepage = "https://github.com/DuarteSantos8/openGym";
    mainProgram = "opengym";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ gerrydoro ];
    platforms = lib.platforms.linux;
  };
})
