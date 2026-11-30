{
  bash,
  coreutils,
  fetchFromGitHub,
  fetchpatch2,
  ghostscript,
  locale,
  zenity,
  gnused,
  lib,
  resholve,
}:

resholve.mkDerivation (finalAttrs: {
  pname = "pdfmm";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "jpfleury";
    repo = "pdfmm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DX/czFumKN8flrYMf1wXZRFj09rDBJtzQkHZSglghUY=";
  };

  patches = [
    (fetchpatch2 {
      name = "fix-empty-args.patch";
      url = "https://github.com/jpfleury/pdfmm/commit/31936e4c689ba1e10e0881f1c89bd9b201dfcf04.patch?full_index=1";
      hash = "sha256-iXEbn70X8Q7LDLeMbRAXSG3PlWSQhZS58ozDfsw0WLQ=";
    })
    (fetchpatch2 {
      name = "add-brazilian-portuguese.patch";
      url = "https://github.com/jpfleury/pdfmm/commit/21cdc2167b3cd9e214d392a0f353391d19c83a71.patch?full_index=1";
      hash = "sha256-VuSdyNYul8fewI4F2pjsYn7S0p93MYioSfXbxevVZXY=";
    })
  ];

  dontBuild = true;

  installPhase = ''
    install -Dm 0755 pdfmm $out/bin/pdfmm
  '';

  solutions.default = {
    scripts = [
      "bin/pdfmm"
    ];
    interpreter = "${bash}/bin/bash";
    inputs = [
      coreutils
      ghostscript
      locale
      zenity
      gnused
    ];
    fake = {
      # only need xmessage if zenity is unavailable
      external = [ "xmessage" ];
    };
    execer = [
      "cannot:${zenity}/bin/zenity"
    ];
    keep."$toutLu" = true;
  };

  meta = {
    description = "Graphical assistant to reduce the size of a PDF file";
    homepage = "https://github.com/jpfleury/pdfmm";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kaikundrat ];
    mainProgram = "pdfmm";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
