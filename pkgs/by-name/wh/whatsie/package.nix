{
  fetchFromGitHub,
  lib,
  stdenv,
  cmake,
  qt6,
  linkFarm,
  hunspellDictsChromium,
  tzdata,
  dictionaries ? [
    hunspellDictsChromium.en-us
  ],
}:

let
  qtwebengineDictionaries = linkFarm "whatsie-qtwebengine-dictionaries" (
    map (d: {
      name = d.dictFileName;
      path = d;
    }) dictionaries
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "whatsie";
  version = "6.3.0";

  src = fetchFromGitHub {
    owner = "keshavbhatt";
    repo = "whatsie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6j98vBfZMqOcl/zzp7nKlz9UIXbKhU2+GaLxhzArLjQ=";
  };

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qtwebengine
  ];

  nativeBuildInputs = [
    cmake
    qt6.qttools
    qt6.wrapQtAppsHook
  ];

  strictDeps = true;

  enableParallelBuilding = true;

  doCheck = true;

  nativeCheckInputs = [ tzdata ];

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  checkPhase = ''
    runHook preCheck

    ctest --output-on-failure --exclude-regex '^tst_(permissions|freedesktop_notifier)$'

    runHook postCheck
  '';

  postInstall = lib.optionalString (dictionaries != [ ]) ''
    install -Dm444 -t $out/share/whatsie/qtwebengine_dictionaries \
      ${qtwebengineDictionaries}/*.bdic
  '';

  meta = {
    homepage = "https://github.com/keshavbhatt/whatsie";
    description = "Feature rich WhatsApp Client for Desktop Linux";
    license = lib.licenses.mit;
    mainProgram = "whatsie";
    maintainers = with lib.maintainers; [ ajgon ];
    platforms = lib.platforms.linux;
  };
})
