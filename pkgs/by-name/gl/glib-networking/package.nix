{
  stdenv,
  lib,
  fetchurl,
  fetchpatch,
  gitMinimal,
  replaceVars,
  meson,
  ninja,
  nixosTests,
  pkg-config,
  glib,
  gettext,
  makeWrapper,
  gnutls,
  libproxy,
  gnome,
  gsettings-desktop-schemas,
  bash,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "glib-networking";
  version = "2.80.1";

  outputs = [
    "out"
    "installedTests"
  ];

  src = fetchurl {
    url = "mirror://gnome/sources/glib-networking/${lib.versions.majorMinor finalAttrs.version}/glib-networking-${finalAttrs.version}.tar.xz";
    hash = "sha256-uA4odBV81VBx8bZxD6C5EdWsXeEGqe4qTJx77mF4L44=";
  };

  patches = [
    (replaceVars ./hardcode-gsettings.patch {
      gds_gsettings_path = glib.getSchemaPath gsettings-desktop-schemas;
    })

    ./installed-tests-path.patch

    # pkcs11 tests provide a relative path that gnutls of course isn't able to
    # load, resulting in test failures
    # https://gitlab.gnome.org/GNOME/glib-networking/-/blob/2.78.1/tls/tests/certificate.c#L926
    # https://gitlab.gnome.org/GNOME/glib-networking/-/blob/2.78.1/tls/tests/connection.c#L3380
    ./disable-pkcs11-tests.patch

    # Note: This doesn't fetch the full patch because fetchpatch silently
    # drops binary patch sections. Those are vendored and applied in
    # `postPatch`. See https://github.com/NixOS/nixpkgs/issues/204320
    (fetchpatch {
      name = "CVE-2026-10028.patch";
      url = "https://gitlab.gnome.org/GNOME/glib-networking/-/commit/d254cea168a7a2c5b594ceb11fea565201d6895f.patch";
      hash = "sha256-RbEf7+4DRXhELwdnzRXGcu+BObhMEkJvlfjR0FjBpY8=";
    })

    (fetchpatch {
      name = "CVE-2026-103963.patch";
      url = "https://gitlab.gnome.org/GNOME/glib-networking/-/commit/2df47856016fdd3ac7544cc7c899b22819c29c4e.patch";
      hash = "sha256-6LK7iRbPCZrnD/CWwrDKsAHtPaDjn6ro4SKNkHC8wxc=";
    })
    (fetchpatch {
      name = "CVE-2026-113623.patch";
      url = "https://gitlab.gnome.org/GNOME/glib-networking/-/commit/03e2d810bff3354830180c972ce2d5e55616f254.patch";
      hash = "sha256-duYuIJtDB/nFNBrOQG4azrZYaPaIEzmWW5fZmw5J5ZQ=";
    })
    (fetchpatch {
      name = "CVE-2026-113622.patch";
      url = "https://gitlab.gnome.org/GNOME/glib-networking/-/commit/b56f23ccc3b9502aab13219070d638265f8e4245.patch";
      excludes = [ "tls/tests/*" ];
      hash = "sha256-w2FaT/E9ejCJYho8wPTpHSfYFetz76SS39gCqk0Jpx4=";
    })
    # Required for the CVE-2026-113624 patch to apply
    (fetchpatch {
      url = "https://gitlab.gnome.org/GNOME/glib-networking/-/commit/b52c1a5903405690eb65115918754d381b87d5e5.patch";
      hash = "sha256-tATxpl/+sXhL3QlIgvkC6dsqOzmlsKV2N490GKEt7vA=";
    })
    # Required for the CVE-2026-113624 patch to apply
    (fetchpatch {
      url = "https://gitlab.gnome.org/GNOME/glib-networking/-/commit/dc5d08c9336dafb44f16eac29e70a0c7dec8dc36.patch";
      hash = "sha256-z0urmEavqdu6Dhm5aOcEjQhWbBZaLzzriDnDRzpPmhE=";
    })
    (fetchpatch {
      name = "CVE-2026-113624.patch";
      url = "https://gitlab.gnome.org/GNOME/glib-networking/-/commit/c31d9ca261fdb79061c9b35a1d93c3b5c8b85edf.patch";
      hash = "sha256-m5VdcrSNw8LlMSgzPdcOba7ug0DhJm3qRY9dSemlikM=";
    })
  ];

  # patch doesn't support binary patches, so use git for the binary parts
  # of the CVE-2026-10028 patch.
  postPatch = ''
    git apply ${./CVE-2026-10028-binary-parts.patch}
  '';

  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    gettext
    makeWrapper
    glib # for gio-querymodules
    gitMinimal # for applying the binary parts of the CVE-2026-10028 patch
  ];

  buildInputs = [
    glib
    gnutls
    libproxy
    gsettings-desktop-schemas
    bash # installed-tests shebangs
  ];

  doCheck = false; # tests need to access the certificates (among other things)

  mesonFlags = [
    "-Dinstalled_tests=true"
    "-Dinstalled_test_prefix=${placeholder "installedTests"}"
  ];

  postFixup = ''
    find "$installedTests/libexec" "$out/libexec" -type f -executable -print0 \
      | while IFS= read -r -d "" file; do
      echo "Wrapping program '$file'"
      wrapProgram "$file" --prefix GIO_EXTRA_MODULES : "$out/lib/gio/modules"
    done
  '';

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "glib-networking";
      versionPolicy = "odd-unstable";
    };

    tests = {
      installedTests = nixosTests.installed-tests.glib-networking;
    };
  };

  meta = {
    description = "Network-related giomodules for glib";
    homepage = "https://gitlab.gnome.org/GNOME/glib-networking";
    license = lib.licenses.lgpl21Plus;
    teams = [ lib.teams.gnome ];
    platforms = lib.platforms.unix;
    badPlatforms = [
      # GIO shared modules are mandatory.
      lib.systems.inspect.platformPatterns.isStatic
    ];
  };
})
