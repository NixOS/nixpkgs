{
  lib,
  python3Packages,
  fetchurl,
  anki,
  qt6,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mnemosyne";
  version = "2.10.1";
  format = "setuptools";

  src = fetchurl {
    url = "mirror://sourceforge/project/mnemosyne-proj/mnemosyne/mnemosyne-${finalAttrs.version}/Mnemosyne-${finalAttrs.version}.tar.gz";
    hash = "sha256-zI79iuRXb5S0Y87KfdG+HKc0XVNQOAcBR7Zt/OdaBP4=";
  };

  nativeBuildInputs = [ qt6.wrapQtAppsHook ];

  buildInputs = [
    anki
    qt6.qtbase
  ];

  propagatedBuildInputs = with python3Packages; [
    cheroot
    cherrypy
    googletrans
    gtts
    matplotlib
    pyopengl
    pyqt6
    pyqt6-webengine
    argon2-cffi
    webob
  ];

  # No tests/ directory in tarball
  doCheck = false;

  postInstall = ''
    mkdir -p $out/share/applications
    mv mnemosyne.desktop $out/share/applications
  '';

  dontWrapQtApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${qtWrapperArgs[@]}")
  '';

  meta = {
    homepage = "https://mnemosyne-proj.org/";
    description = "Spaced-repetition software";
    mainProgram = "mnemosyne";
    longDescription = ''
      The Mnemosyne Project has two aspects:

        * It's a free flash-card tool which optimizes your learning process.
        * It's a research project into the nature of long-term memory.

      We strive to provide a clear, uncluttered piece of software, easy to use
      and to understand for newbies, but still infinitely customisable through
      plugins and scripts for power users.

      ## Efficient learning

      Mnemosyne uses a sophisticated algorithm to schedule the best time for
      a card to come up for review. Difficult cards that you tend to forget
      quickly will be scheduled more often, while Mnemosyne won't waste your
      time on things you remember well.

      ## Memory research

      If you want, anonymous statistics on your learning process can be
      uploaded to a central server for analysis. This data will be valuable to
      study the behaviour of our memory over a very long time period. The
      results will be used to improve the scheduling algorithms behind the
      software even further.
    '';
    # <https://sourceforge.net/projects/mnemosyne-proj/> and <https://sourceforge.net/code-snapshots/cvs/m/mn/mnemosyne-proj.zip>'s license say GPLv2
    # openSM2sync uses LGPLv3, according to v2.10.1's top level LICENSE file, and the included license.
    license =
      with lib.licenses;
      AND [
        gpl2
        lgpl3
      ];
  };
})
