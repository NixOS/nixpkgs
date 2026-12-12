{
  lib,
  stdenv,
  fetchurl,
  fetchpatch,
  docutils,
  glib,
  meson,
  mesonEmulatorHook,
  ninja,
  nixosTests,
  pkg-config,
  gettext,
  withIntrospection ?
    lib.meta.availableOn stdenv.hostPlatform gobject-introspection
    && stdenv.hostPlatform.emulatorAvailable buildPackages,
  buildPackages,
  gobject-introspection,
  gi-docgen,
  libxslt,
  fixDarwinDylibNames,
  gnome,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "json-glib";
  version = "1.10.8";

  outputs = [
    "out"
    "dev"
    "installedTests"
  ]
  ++ lib.optional withIntrospection "devdoc";

  src = fetchurl {
    url = "mirror://gnome/sources/json-glib/${lib.versions.majorMinor finalAttrs.version}/json-glib-${finalAttrs.version}.tar.xz";
    hash = "sha256-VcXBQaVkJFuPj752mGY8h6RaczPCosVvBvgRq3OyEt0=";
  };

  patches = [
    # Add option for changing installation path of installed tests.
    ./meson-add-installed-tests-prefix-option.patch

    # Required for the CVE-2026-120194 patch to apply
    (fetchpatch {
      url = "https://gitlab.gnome.org/GNOME/json-glib/-/merge_requests/105.patch";
      hash = "sha256-YvVgLSCS+TxQECSt0HgF3oiDdcjAfIGcIJxIr1Sw7rI=";
    })
    # Required for the CVE-2026-120194 patch to apply
    (fetchpatch {
      url = "https://gitlab.gnome.org/GNOME/json-glib/-/commit/9ca49338a42b0ffa63bfa96cebc3756d9bab3b7d.patch";
      hash = "sha256-xyDqvJZGMSi8CroDc1Wwk+2u4l84VVmFCUmUOmDFseM=";
    })
    (fetchpatch {
      name = "CVE-2026-120194.patch";
      url = "https://gitlab.gnome.org/GNOME/json-glib/-/merge_requests/109.diff";
      hash = "sha256-BHVuGEqakzFDivwZ/+afKgX2tvBoox6RQ2whv06eyXw=";
    })
  ];

  strictDeps = true;

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    docutils # for rst2man, rst2html5
    meson
    ninja
    pkg-config
    gettext
    glib
    libxslt
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    fixDarwinDylibNames
  ]
  ++ lib.optionals withIntrospection [
    gobject-introspection
    gi-docgen
  ]
  ++ lib.optionals (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    mesonEmulatorHook
  ];

  propagatedBuildInputs = [
    glib
  ];

  mesonFlags = [
    "-Dinstalled_test_prefix=${placeholder "installedTests"}"
    (lib.mesonEnable "introspection" withIntrospection)
    (lib.mesonEnable "documentation" withIntrospection)
  ];

  doCheck = true;

  postFixup = ''
    # Move developer documentation to devdoc output.
    # Cannot be in postInstall, otherwise _multioutDocs hook in preFixup will move right back.
    if [[ -d "$out/share/doc" ]]; then
        find -L "$out/share/doc" -type f -regex '.*\.devhelp2?' -print0 \
          | while IFS= read -r -d ''' file; do
            moveToOutput "$(dirname "''${file/"$out/"/}")" "$devdoc"
        done
    fi
  '';

  passthru = {
    tests = {
      installedTests = nixosTests.installed-tests.json-glib;
      pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    };

    updateScript = gnome.updateScript {
      packageName = "json-glib";
      versionPolicy = "odd-unstable";
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Library providing (de)serialization support for the JavaScript Object Notation (JSON) format";
    homepage = "https://gitlab.gnome.org/GNOME/json-glib";
    license = lib.licenses.lgpl21Plus;
    teams = [ lib.teams.gnome ];
    platforms = with lib.platforms; unix;
    pkgConfigModules = [ "json-glib-1.0" ];
  };
})
