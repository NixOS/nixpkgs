{
  lib,
  stdenv,
  fetchurl,
  zlibSupport ? true,
  zlib,
  sslSupport ? true,
  openssl,
  idnSupport ? true,
  libidn,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gloox";
  version = "1.0.28";

  src = fetchurl {
    url = "https://camaya.net/download/gloox-${finalAttrs.version}.tar.bz2";
    sha256 = "sha256-WRvRLCSe3gtQoe9rmawN6O+cG6T9Lhhvl6dAIVzFlmw=";
  };

  patches = [
    # Clang rejects `{ 0 }` as SSL_export_keying_material's context pointer
    # argument. Use a plain `0` rather than `nullptr`: gloox's ./configure
    # unconditionally adds `-ansi` (C++98) on all non-Windows platforms, and
    # while Clang tolerates `nullptr` there as an extension, GCC hard-errors
    # on it as an undeclared identifier.
    ./tls-openssl-clang.patch
  ];

  # needed since gcc12
  postPatch = ''
    substituteInPlace \
      src/tests/tag/tag_perf.cpp \
      src/tests/zlib/zlib_perf.cpp \
      --replace-fail \
        "#include <sys/time.h>" \
        $'#include <ctime>\n#include <sys/time.h>'

    substituteInPlace src/examples/*.cpp \
      --replace-fail \
        "#include <stdio.h>" \
        $'#include <ctime>\n#include <stdio.h>'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = lib.flatten [
    (lib.optional zlibSupport zlib)
    (lib.optional sslSupport openssl)
    (lib.optional idnSupport libidn)
  ];

  # Config script runs on the build platform when other packages are built
  postFixup = ''
    patchShebangs --build $out/bin/gloox-config
  '';

  meta = {
    description = "Portable high-level Jabber/XMPP library for C++";
    mainProgram = "gloox-config";
    homepage = "http://camaya.net/gloox";
    license = lib.licenses.gpl3;
    maintainers = [ lib.maintainers.philocalyst ];
    platforms = lib.platforms.unix;
  };
})
