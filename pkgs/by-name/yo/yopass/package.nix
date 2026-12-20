{
  aws-lc,
  cacert,
  callPackage,
  fetchFromGitHub,
  lib,
  makeBinaryWrapper,
  nixosTests,
  pkg-config,
  rustPlatform,
}:
let
  version = "17.1.0";
  src = fetchFromGitHub {
    owner = "jhaals";
    repo = "yopass";
    tag = version;
    hash = "sha256-V6nznTZbiBJJVg1cN01unafmklzsRixWyZsIzylpWZQ=";
  };

  cli = callPackage ./cli.nix { inherit src version; };
  website = callPackage ./website.nix { inherit src version; };
in
rustPlatform.buildRustPackage (finalAttrs: {
  inherit version src;
  pname = "yopass";

  __structuredAttrs = true;

  cargoRoot = "server";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoHash = "sha256-EvNRcfhjea8KPXlxYX526OOr6HM001INcNqia7HzGYE=";

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  checkType = "debug";

  nativeCheckInputs = [ cacert ];

  env.YOPASS_VERSION = finalAttrs.version;

  postInstall = ''
    ln -s ${cli}/bin/yopass $out/bin/yopass
    wrapProgram $out/bin/yopass-server \
      --set-default ASSET_PATH ${website}
  '';

  passthru = {
    inherit cli website;
    tests = nixosTests.yopass;
  };

  meta = {
    description = "Secure sharing of secrets, passwords and files";
    homepage = "https://github.com/jhaals/yopass";
    changelog = "https://github.com/jhaals/yopass/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      ivarmedi
      fraggerfox
    ];
    mainProgram = "yopass";
    platforms = lib.platforms.unix;
  };
})
