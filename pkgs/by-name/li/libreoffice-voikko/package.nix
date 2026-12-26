{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  libvoikko,
  unzip,
  voikko-fi,
  zip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "libreoffice-voikko";
  version = "5.0";

  src = fetchFromGitHub {
    owner = "voikko";
    repo = "libreoffice-voikko";
    tag = "rel-${finalAttrs.version}";
    hash = "sha256-KGkphGK3lxK45TJvyDKuEz+T0iCh3wbDkXuAmL9Tkec=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ zip ];

  dontConfigure = true;

  postPatch = ''
    # The extension does `from libvoikko import Voikko`, but nixpkgs has no
    # Python package for the binding. Bundle libvoikko.py (from the very same
    # source as the libvoikko package, so the versions always match) into the
    # extension, which is what upstream's STANDALONE_EXTENSION build mode is for.
    install -m644 ${libvoikko.src}/libvoikko/python/libvoikko.py oxt/pythonpath/libvoikko.py
    mkdir voikko  # directory the standalone mode scans for extra bundled files; intentionally empty

    # NixOS has no global library path: load libvoikko by absolute path.
    substituteInPlace oxt/pythonpath/libvoikko.py \
      --replace-fail 'fileName = "libvoikko.so.1"' \
                     'fileName = "${lib.getLib libvoikko}/lib/libvoikko.so.1"'

    # Search the Nix-provided Finnish dictionary first. libvoikko still falls
    # back to its own defaults afterwards ($VOIKKO_DICTIONARY_PATH, ~/.voikko,
    # /etc/voikko), so users can add other languages there.
    substituteInPlace oxt/pythonpath/VoikkoHandlePool.py \
      --replace-fail 'return os.path.join(self.getInstallationPath(), "voikko")' \
                     'return "${voikko-fi}/share/voikko-fi"'
  '';

  buildPhase = ''
    runHook preBuild

    # Stage the extension files in build/oxt (what `make oxt` does first)...
    make extension-files STANDALONE_EXTENSION=1

    # ...and zip them ourselves instead of via `make oxt`, with a sorted file
    # list, normalised timestamps and no extra file attributes (-X), so that
    # the .oxt is reproducible. (Don't pass ZIP=... to make: Info-ZIP reads
    # $ZIP from the environment as default options and gets confused.)
    find build/oxt -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
    (cd build/oxt && find . -type f | LC_ALL=C sort | zip -X -9 ../voikko.oxt -@)

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 build/voikko.oxt $out/share/libreoffice-voikko/voikko.oxt

    # Also ship the unpacked extension. The .oxt is a compressed zip, so Nix
    # cannot see the libvoikko/voikko-fi store paths inside it; the plain-text
    # files here make them real runtime references (keeps them from being
    # garbage collected while this package is installed).
    cp -r --no-preserve=mode build/oxt $out/share/libreoffice-voikko/voikko

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ unzip ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    ext=$out/share/libreoffice-voikko/voikko
    grep -qF '${lib.getLib libvoikko}/lib/libvoikko.so.1' $ext/pythonpath/libvoikko.py
    grep -qF '${voikko-fi}/share/voikko-fi' $ext/pythonpath/VoikkoHandlePool.py
    test -f $ext/META-INF/manifest.xml
    test -f $ext/description.xml

    oxt=$out/share/libreoffice-voikko/voikko.oxt
    oxtContents=$(mktemp -d)
    unzip -q "$oxt" -d "$oxtContents"
    diff -r "$oxtContents" "$ext"

    runHook postInstallCheck
  '';

  passthru.oxt = "${finalAttrs.finalPackage}/share/libreoffice-voikko/voikko.oxt";

  meta = {
    description = "Finnish spell checker, grammar checker and hyphenator extension for LibreOffice, based on Voikko";
    longDescription = ''
      A LibreOffice extension (`.oxt`) that uses libvoikko for spell checking,
      grammar checking and hyphenation. Finnish is provided by `voikko-fi`.

      The wrapped LibreOffice in nixpkgs cannot load extensions from the Nix
      store by itself, so the extension has to be installed once per user, e.g.
      with `unopkg add <this package>/share/libreoffice-voikko/voikko.oxt`
      or through Tools > Extension Manager in LibreOffice.
    '';
    homepage = "https://voikko.puimula.org/";
    changelog = "https://github.com/voikko/libreoffice-voikko/blob/rel-${finalAttrs.version}/ChangeLog";
    license = with lib.licenses; [
      mpl20
      gpl3Plus
    ];
    maintainers = with lib.maintainers; [ jluttine ];
    platforms = lib.platforms.linux;
  };
})
