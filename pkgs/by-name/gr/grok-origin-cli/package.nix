{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:

let
  inherit (stdenv) hostPlatform;
  sources = {
    aarch64-darwin = fetchurl {
      url = "https://downloads.cursor.com/co/2026.12.10-14-21-52-3332ebe/darwin-arm64/co.tar.gz";
      hash = "sha256-CLctT5mXMpVFfvxacXCcqc0fsxbWMd3gjKzcTuPRosg=";
    };
    aarch64-linux = fetchurl {
      url = "https://downloads.cursor.com/co/2026.12.10-14-21-52-3332ebe/linux-arm64/co.tar.gz";
      hash = "sha256-Hnjlnq9jipx0yV76dBqsn2yT7VTPznv/h28EaTbcor8=";
    };
    x86_64-linux = fetchurl {
      url = "https://downloads.cursor.com/co/2026.12.10-14-21-52-3332ebe/linux-x64/co.tar.gz";
      hash = "sha256-RgQAIpXsBF316HlwPJMwq5+Mv6ams8GgUGM0+zDlUdI=";
    };
  };
in
stdenv.mkDerivation {
  pname = "grok-origin-cli";
  version = "2026.12.10-14-21-52-3332ebe";

  __structuredAttrs = true;
  strictDeps = true;

  src = sources.${hostPlatform.system};

  # The source tarball does not have a single top-level directory.
  preUnpack = ''
    mkdir source
    cd source
  '';
  sourceRoot = ".";

  nativeBuildInputs = lib.optionals hostPlatform.isLinux [ autoPatchelfHook ];

  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 origin $out/bin/origin

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    inherit sources;
    updateScript = ./update.sh;
  };

  meta = {
    description = "CLI for the Origin code hosting platform";
    homepage = "https://docs.grok.com/build/agents-window/origin/cli";
    downloadPage = "https://downloads.cursor.com/origin/install.sh";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ omarjatoi ];
    mainProgram = "origin";
    platforms = builtins.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
