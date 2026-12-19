{
  lib,
  stdenv,
  fetchFromGitLab,
  autoreconfHook,
  bison,
  flex,
  pkg-config,
  validatePkgConfig,
  libgcrypt,
  libgpg-error,
  libudfread,
  runCommandCC,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libaacs";
  version = "0.12.0";

  src = fetchFromGitLab {
    domain = "code.videolan.org";
    owner = "videolan";
    repo = "libaacs";
    tag = finalAttrs.version;
    hash = "sha256-ZUr8cqUx5yePXY87HUH8MlucClvXU9y/sn51SI8CuyM=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    bison
    flex
    pkg-config
    validatePkgConfig
  ];

  buildInputs = [
    libgcrypt
    libgpg-error
    libudfread
  ];

  postPatch = lib.optionalString stdenv.hostPlatform.isStatic ''
    echo "Requires.private: libgcrypt gpg-error" >> src/libaacs.pc.in
  '';

  enableParallelBuilding = true;

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
      versionCheck = true;
    };
    link =
      runCommandCC "libaacs-link-test"
        {
          nativeBuildInputs = [ pkg-config ];
          buildInputs = [ finalAttrs.finalPackage ];
        }
        ''
          $CC -x c - -o "$out" $($PKG_CONFIG --cflags --libs libaacs) <<'EOF'
          #include <libaacs/aacs.h>
          int main(void) {
            AACS *aacs = aacs_init();
            if (!aacs) return 1;
            aacs_close(aacs);
            return 0;
          }
          EOF
          ${lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''"$out"''}
        '';
  };

  meta = {
    description = "Library for playing AACS-protected Blu-ray discs";
    longDescription = ''
      libaacs lets libbluray play AACS-protected Blu-ray discs. It does
      not include decryption keys or certificates.

      See the [ArchWiki](https://wiki.archlinux.org/title/Blu-ray) for setup
      instructions and [VideoLAN](https://www.videolan.org/legal.html) for
      legal information.
    '';
    homepage = "https://www.videolan.org/developers/libaacs.html";
    changelog = "https://code.videolan.org/videolan/libaacs/-/blob/${finalAttrs.src.tag}/ChangeLog";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ iamanaws ];
    mainProgram = "aacs_info";
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "libaacs" ];
  };
})
