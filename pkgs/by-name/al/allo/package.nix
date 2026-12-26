{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  installFonts,
  python3,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "allo";
  version = "1.1.1";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "joshpuckett";
    repo = "allo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NsQsnbz3Vtles3eityzGkSww71ZhNQPBNk3AxXTtU0U=";
  };

  postPatch = ''
    rm -rf fonts
    substituteInPlace allo.css allo-friendly.css \
      --replace-fail "./fonts/webfonts/" "./"
  '';

  nativeBuildInputs = [
    installFonts
    (python3.withPackages (
      ps: with ps; [
        afdko
        brotli
        cffsubr
        fonttools
        ufo2ft
        ufolib2
        zopfli
      ]
    ))
  ];

  buildPhase = ''
    runHook preBuild

    python3 build.py

    runHook postBuild
  '';

  postInstall = ''
    install -Dm644 allo.css allo-friendly.css -t "$webfont/share/fonts/woff2"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Friendly sans-serif typeface optimized for screens and interfaces";
    homepage = "https://allo.joshpuckett.me";
    changelog = "https://github.com/joshpuckett/allo/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.ofl;
    maintainers = with lib.maintainers; [ moraxyc ];
    platforms = lib.platforms.all;
  };
})
