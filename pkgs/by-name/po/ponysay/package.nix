{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
  texinfo,
  versionCheckHook,
  enableUnfree ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ponysay";
  # Unstable for compatibility with new Python: https://github.com/erkin/ponysay/issues/295
  version = "3.0.3-unstable-2021-03-27";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "erkin";
    repo = "ponysay";
    rev = "8a2c71416e70e4e7b0931917ebfd6479f51ddf9a";
    hash = "sha256-LNc83E+7NFYYILORElNlYC7arQKGUJHv6phu+vM5xpQ=";
  };

  nativeBuildInputs = [
    python3
    texinfo
  ];
  buildInputs = [ python3 ];

  postPatch = ''
    patchShebangs --build .
    substituteInPlace src/balloon.py --replace-fail \
        $'\'\'\'\n        Constructor' \
        $'r\'\'\'\n        Constructor'
  '';

  setupFlags = [
    "--prefix=${placeholder "out"}"
    "--freedom=${if enableUnfree then "partial" else "strict"}"
    "--with-shared-cache=${placeholder "out"}/share/ponysay"
    "--with-bash"
  ];

  buildPhase = ''
    runHook preBuild

    python3 setup.py "''${setupFlags[@]}" build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    python3 setup.py "''${setupFlags[@]}" prebuilt

    runHook postInstall
  '';

  doInstallCheck = false; # set to true when updated to a stable version
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Cowsay reimplementation for ponies";
    homepage = "https://erkin.party/ponysay/";
    changelog = "https://github.com/erkin/ponysay/blob/${finalAttrs.src.rev}/CHANGELOG";
    # Some pony images restrict commercial redistribution; see COPYING.
    license = [ lib.licenses.gpl3Plus ] ++ lib.optional enableUnfree lib.licenses.unfree;
    maintainers = with lib.maintainers; [ ulysseszhan ];
    platforms = lib.platforms.unix;
  };
})
