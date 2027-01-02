{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  avahi-compat,
  node-gyp,
  stdenv,
  nix-update-script,
  nodejs,
}:

buildNpmPackage (finalAttrs: {
  pname = "fx-cast-bridge";
  version = "0.3.1-unstable-2026-10-29";

  src = fetchFromGitHub {
    owner = "hensm";
    repo = "fx_cast";
    rev = "d5cee65cc5776fd79a2fefb743fe94e1977b0932";
    hash = "sha256-lIEllkxt9FaiTxfVzHV0k6Oszhd4D4ZyD6KaiwCElK8=";
  };

  sourceRoot = "${finalAttrs.src.name}/bridge";

  patches = [
    ./fix-install.patch
  ];

  postPatch = ''
    substituteInPlace bin/lib/paths.js \
      --replace-fail "../../../" "../../"
  '';

  npmDepsHash = "sha256-ZrXrZJghmnjAI2+W7WA0CEtTj50/6rHPXhYXf533efo=";

  env.NIX_BIN_PATH = "${placeholder "out"}/bin/${finalAttrs.meta.mainProgram}";

  nativeBuildInputs = [ node-gyp ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ avahi-compat ];

  # Force rebuilding the dns_sd module against nixpkgs' avahi-compat
  preBuild = ''
    npm run install -- --node-version=${lib.versions.major nodejs.version}
  '';

  postInstall = ''
    mkdir -p $out/lib/mozilla/native-messaging-hosts
    mv dist/bridge/fx_cast_bridge.json $out/lib/mozilla/native-messaging-hosts
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Implementation of the Chrome Sender API (Chromecast) within Firefox";
    homepage = "https://hensm.github.io/fx_cast/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bot-wxt1221 ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "fx_cast_bridge";
  };
})
