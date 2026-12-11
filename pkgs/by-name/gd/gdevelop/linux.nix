{
  stdenv,
  fetchurl,
  appimageTools,

  version,
  pname,
  meta,
  passthru,
}:
let
  src =
    if stdenv.hostPlatform.system == "x86_64-linux" then
      fetchurl {
        url = "https://github.com/4ian/GDevelop/releases/download/v${version}/GDevelop-5-${version}.AppImage";
<<<<<<< HEAD
<<<<<<< HEAD
        hash = "sha256-oiy68e4nsIJyTxb0AiDr2oFsTmYEQu3JbCg21bZvjSI=";
=======
<<<<<<< HEAD
        hash = "sha256-oiy68e4nsIJyTxb0AiDr2oFsTmYEQu3JbCg21bZvjSI=";
=======
        hash = "sha256-tj/cwFZmpwyK35FVltCcTPqZBEllNe6GtdZftagz5Zo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        hash = "sha256-tj/cwFZmpwyK35FVltCcTPqZBEllNe6GtdZftagz5Zo=";
=======
        hash = "sha256-oiy68e4nsIJyTxb0AiDr2oFsTmYEQu3JbCg21bZvjSI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      }
    else
      throw "${pname}-${version} is not supported on ${stdenv.hostPlatform.system}";
  appimageContents = appimageTools.extract {
    inherit pname version src;
    postExtract = ''
      substituteInPlace $out/gdevelop.desktop --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=gdevelop'
    '';
  };
in
appimageTools.wrapType2 {
  inherit
    pname
    version
    src
    meta
    passthru
    ;

  extraInstallCommands = ''
    mkdir -p $out/share/applications
    cp ${appimageContents}/gdevelop.desktop $out/share/applications
    mkdir -p $out/share/icons
    cp -r ${appimageContents}/usr/share/icons/hicolor $out/share/icons
  '';

}
