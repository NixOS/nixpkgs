{
  lib,
  mkDerivation,
  stdenv,
  libbsd,
}:
mkDerivation {
  path = "usr.sbin/makefs";

  extraPaths = lib.optionals stdenv.hostPlatform.isLinux [
    "lib/libutil/fmt_scaled.c"
    "sys/sys"
    "sys/ufs"
    "sys/msdosfs"
    "sys/dev"
  ];

  patches = lib.optional stdenv.hostPlatform.isLinux ./compat.patch;

  buildInputs = lib.optional stdenv.hostPlatform.isLinux libbsd;

  preBuild = lib.optionalString stdenv.hostPlatform.isLinux ''
    ln -s "$BSDSRCDIR" include/bsdroot
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    mkdir input
    for size in 4194304 4m; do
      "$out/bin/makefs" -t ffs -s "$size" image input
      test "$(wc -c < image)" -eq 4194304
    done

    runHook postInstallCheck
  '';

  meta = {
    description = "Create a file system image from a directory tree";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        bsdOriginal
        unicode-dfs-2015 # Case folding data in msdosfs_unicode.c
      ];
    mainProgram = "makefs";
    platforms = lib.platforms.openbsd ++ lib.platforms.linux;
  };
}
