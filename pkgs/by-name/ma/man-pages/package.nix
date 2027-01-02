{
  lib,
  stdenv,
  resholve,
  fetchurl,
  bash,
  coreutils,
  diffutils,
  directoryListingUpdater,
  findutils,
  git,
  gnugrep,
  gnused,
  groff,
  man,
  nixosTests,
  pcre2,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "man-pages";
  version = "6.21.1";

  # `man` is first: most people installing `man-pages` want man pages.
  # The binaries could be split to a separate package (as upstream suggests),
  # but storing in a separate not-installed-by-default output is easier,
  # and has a similar effect.
  outputs = [
    "man"
    "out"
  ];

  src = fetchurl {
    url = "mirror://kernel/linux/docs/man-pages/man-pages-${finalAttrs.version}.tar.xz";
    hash = "sha256-VKJS9oWri292vtd0gQvowrLW8JC183HP7Ipz044na8I=";
  };

  # See https://git.kernel.org/pub/scm/docs/man-pages/man-pages.git/tree/man/man7/man.7,
  # https://github.com/NixOS/nixpkgs/issues/498875
  postPatch = ''
    substituteInPlace man/man7/man.7 \
      --replace-fail '.so man7/groff_man.7' '.so ${lib.getMan groff}/share/man/man7/groff_man.7'
  '';

  nativeInstallCheckInputs = [ man ];

  dontBuild = true;
  enableParallelInstalling = true;
  doInstallCheck = true;

  makeFlags = [
    "-R"
    "VERSION=${finalAttrs.version}"
    "prefix=${placeholder "out"}"
    "bindir=${placeholder "out"}/bin"
    "mandir=${placeholder "man"}/share/man"
  ];

  preConfigure = ''
    # If not provided externally, the makefile will attempt to determine the
    # date and time of the release from the Git repository log, which is not
    # available in the distributed tarball. We therefore supply it from
    # $SOURCE_DATE_EPOCH, which is based on the most recent modification time
    # of all source files. Cf.
    # nixpkgs/pkgs/build-support/setup-hooks/set-source-date-epoch-to-latest.sh
    export DISTDATE="$(date --utc --date="@$SOURCE_DATE_EPOCH")"
  '';

  preFixup = lib.concatStringsSep "\n" (
    map (resholve.phraseSolution "man-pages-resholved") finalAttrs.passthru.solutions
  );

  installCheckPhase = ''
    runHook preInstallCheck

    # Check for a few well-known man pages
    for page in ldd write printf null hosts random ld.so; do
      man -M "$man/share/man" -P cat "$page" >/dev/null
    done

    runHook postInstallCheck
  '';

  passthru = {
    tests = { inherit (nixosTests) man; };
    updateScript = directoryListingUpdater {
      url = "https://www.kernel.org/pub/linux/docs/man-pages/";
    };
    solutions = [
      {
        scripts = [
          "bin/diffman-git"
          "bin/git-bisect-rebase--callback"
          "bin/git-bisect-rebase--continue"
          "bin/git-bisect-rebase--iteration"
          "bin/git-bisect-rebase"
          "bin/lman"
          "bin/mansect"
          "bin/mansectf"
          "bin/pdfman"
          "bin/sortman"
        ];
        interpreter = lib.getExe bash;
        inputs = [
          "bin"
          bash
          coreutils
          diffutils
          findutils
          findutils
          git
          gnugrep
          gnused
          groff
          man
          pcre2
          xdg-utils
        ];
        execer = [
          "cannot:${lib.getExe git}"
          "cannot:${lib.getExe' diffutils "diff"}"
          "cannot:${lib.getExe' pcre2 "pcre2grep"}"
          "cannot:${lib.getExe' xdg-utils "xdg-open"}"
          "cannot:bin/git-bisect-rebase--continue"
          "cannot:bin/git-bisect-rebase--iteration"
          "cannot:bin/lman"
          "cannot:bin/mansect"
          "cannot:bin/sortman"
        ];
      }

      {
        # grepc_c and grepc_mk aren't parsable by resholve/oil.
        # Fortunately, they don't have any external dependencies.
        scripts = [ "bin/grepc" ];
        interpreter = lib.getExe bash;
        inputs = [
          bash
          coreutils
          findutils
          gnugrep
          pcre2
        ];
        keep = {
          "$x" = true;
        };
        execer = [
          "cannot:${lib.getExe' pcre2 "pcre2grep"}"
        ];
      }
    ];
  };

  meta = {
    description = "Linux development manual pages";
    longDescription = ''
      This package provides the manual pages in its "man" output,
      and various utility programs in its "out" output.

      Only the "man" output is installed by default.
    '';
    homepage = "https://www.kernel.org/doc/man-pages/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ mdaniels5757 ];
    platforms = lib.platforms.unix;
    outputsToInstall = [ "man" ];
    priority = 30; # if a package comes with its own man page, prefer it
  };
})
