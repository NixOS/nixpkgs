{
  lib,
  symlinkJoin,
  makeBinaryWrapper,
  lilypond,
  openlilylib-fonts,
  makeFontsConf,
  stdenvNoCC,
  extraFonts ? [ ],
  extraWrapperArgs ? [ ],
}:

lib.appendToName "with-fonts" (symlinkJoin {
  inherit (lilypond)
    pname
    outputs
    version
    meta
    ;

  paths = [
    lilypond
  ]
  # relevant for lilypond-unstable-with-fonts
  ++ (openlilylib-fonts.override { inherit lilypond; }).all;

  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild =
    let
      wrapperArgs = toString (
        [
          "--set LILYPOND_DATADIR $out/share/lilypond/${lilypond.version}"
        ]
        ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [
          "--set FONTCONFIG_FILE ${makeFontsConf { fontDirectories = extraFonts; }}"
        ]
        ++ extraWrapperArgs
      );
    in
    ''
      for p in $out/bin/*; do
        wrapProgram "$p" ${wrapperArgs}
      done

      ln -s ${lilypond.man} $man
    '';
})
