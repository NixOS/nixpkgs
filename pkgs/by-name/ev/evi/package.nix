{
  stdenv,
  lib,
  fetchFromCodeberg,
  fetchpatch,
  gitUpdater,
  vimUtils,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "evi";
  version = "10.0";

  __structuredAttrs = true;

  src = fetchFromCodeberg {
    owner = "evi-editor";
    repo = "evi";
    tag = "evi${finalAttrs.version}-release";
    hash = "sha256-e869ThqlNuGxoPR38JwMU6Qjbs4m0u6reD90RgQIoLM=";
  };

  patches = [
    (fetchpatch {
      name = "0001-evi-CVE-2026-160591.patch";
      url = "https://codeberg.org/evi-editor/evi/commit/7c194bfe9c534404bf70bfad03f6aa92e3de1e05.patch";
      hash = "sha256-CfGtuNfzX8h8AHO/irLQauLJepbB63Ig2d/8es1yx3o=";
    })
  ];

  postPatch =
    # Drop vim searches, it does not use the same variable naming as evi. (TODO submit upstream)
    # Hardcode install location of the fallback, so it works without putting the binaries on PATH.
    ''
      substituteInPlace src/evitutor \
        --replace-fail \
          'seq="evi vim vim81 vim80 vim8 vim74 vim73 vim72 vim71 vim70 vim7 vim6 vi"' \
          'seq="evi"' \
        --replace-fail \
          'seq="gevi gvim81 gvim80 gvim8 gvim74 gvim73 gvim72 gvim71 gvim70 gvim7 gvim6 $seq"' \
          'seq="gevi $seq"' \
        --replace-fail \
          'VIM=evi' \
          'VIM=${placeholder "out"}/bin/evi'
    '';

  strictDeps = true;

  buildInputs = [ ncurses ];

  enableParallelBuilding = true;

  # TODO investigate, causes buffer overflow on startup
  hardeningDisable = [ "fortify" ];

  passthru = {
    customizable = vimUtils.makeCustomizable finalAttrs.finalPackage;
    inherit (finalAttrs.finalPackage.passthru.customizable) customize;

    updateScript = gitUpdater {
      rev-prefix = "evi";
      rev-suffix = "-release";
    };
  };

  meta = {
    description = "AI-free hard-fork of Vim 9.1.0";
    longDescription = ''
      EVi is an advanced modal text editor designed for programmers and system administrators. It is a hard fork from
      Vim v9.1.0 (Jan 2024), created to build further upon the foundations of Vim while avoiding the use of AI entirely.

      For info on how to migrate from Vim to EVi, see
      https://codeberg.org/evi-editor/evi/src/tag/${finalAttrs.src.tag}/MIGRATING.md
    '';
    homepage = "https://evi-editor.codeberg.page";
    license = lib.licenses.vim;
    maintainers = [ lib.maintainers.OPNA2608 ];
    platforms = lib.platforms.unix;
    mainProgram = "evi";
  };
})
