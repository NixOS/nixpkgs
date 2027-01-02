# Prepared with Lumo (https://lumo.proton.me/)
# Requires `virtualisation.podman.enable = true;`
{
  lib,
  fetchFromGitHub,
  python3Packages,
  icoutils,
  cosign,
  podman,
  tesseract,
  nix-update-script,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "dangerzone";
  version = "0.11.2";

  pyproject = true;

  src = fetchFromGitHub {
    owner = "freedomofpress";
    repo = "dangerzone";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iRNl5HCHGGLQNxTU09yda4jN5Z+ZUPNG1POISKYeRv8=";
  };

  build-system = [ python3Packages.poetry-core ];

  nativeBuildInputs = [
    icoutils
  ];

  # [tool.poetry.dependencies] in pyproject.toml
  dependencies = with python3Packages; [
    click
    colorama
    packaging
    platformdirs
    pymupdf
    pyside6
    pyxdg
    requests
    shiboken6
  ];

  # Dangerzone shells out to `podman` and expects a working rootless Podman.
  # Making the binary resolvable here is all a package can do; NixOS users
  # still need `virtualisation.podman.enable = true;` (and
  # `virtualisation.containers.enable = true;`), which a package cannot set.
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ podman ])
  ];

  # The test suite needs Podman, a container image and a Qt display, none of
  # which are available in the build sandbox. Uncomment if the default check
  # phase fails in OfBorg:
  # doCheck = false;

  postPatch = ''
    # Upstream's metadata declares "PySide6-Essentials", which nixpkgs does
    # not ship (there is no Essentials/Addons split). Strip it so
    # pythonRuntimeDepsCheckHook passes; pyside6 provides the modules.
    sed -i '/^PySide6-Essentials[[:space:]]*=/d' pyproject.toml

    # Two Linux assumptions that break under Nix:
    #   1. get_resource_path() uses Path(sys.prefix) / "share" / "dangerzone"
    #   2. get_tessdata_dir() only probes /usr/share/tessdata, etc.
    substituteInPlace dangerzone/util.py \
      --replace-fail 'prefix = Path(sys.prefix) / "share" / "dangerzone"' \
                     "prefix = Path(\"$out/share/dangerzone\")" \
      --replace-fail 'tessdata_dirs = [' \
                     "tessdata_dirs = [ Path(\"${tesseract}/share/tessdata\"),"
  '';

  # Upstream's `poetry run mazette install` populates share/vendor with cosign
  # (and podman/gvproxy on macOS only) and share/tessdata. On Linux tessdata
  # comes from tesseract and podman from the wrapper above, but cosign is
  # required to download and verify the sandbox image signatures
  # (dangerzone/updater/cosign.py), so install it into share/vendor/cosign.
  # Upstream pins cosign 3.1.6; nixpkgs currently ships 3.1.7.
  postInstall = ''
    mkdir -p $out/share/dangerzone/vendor

    # Verify this directory exists in the source tarball. If share/ is only
    # created by `mazette install` (not run here), build the icon instead.
    if [ -d share ]; then
      cp -r share/. $out/share/dangerzone/
    fi

    ln -s ${lib.getExe cosign} $out/share/dangerzone/vendor/cosign

    # Desktop entry, same file the .deb ships (install/linux/).
    # The entry's Exec=dangerzone %F resolves via $out/bin on PATH.
    install -Dm644 install/linux/press.freedom.dangerzone.desktop \
      $out/share/applications/press.freedom.dangerzone.desktop

    # Icons: share/dangerzone.ico bundles every raster size upstream has.
    # Extract each size with icotool (filenames NAME_<W>x<H>x<bpp>.png)
    # and install into the matching hicolor directory, so GNOME never has
    # to scale an icon up.
    if [ -f $out/share/dangerzone/dangerzone.ico ]; then
      rm -rf icon-extract && mkdir icon-extract
      icotool -x -o icon-extract $out/share/dangerzone/dangerzone.ico
      for f in icon-extract/*.png; do
        dim=$(basename "$f" | sed -E 's/.*_([0-9]+x[0-9]+)x[0-9]+\.png/\1/')
        install -Dm644 "$f" \
          "$out/share/icons/hicolor/$dim/apps/press.freedom.dangerzone.png"
      done

      # Legacy fallback for non-hicolor consumers: the largest extracted size.
      largest=$(ls -S icon-extract/*.png | head -n1)
      install -Dm644 "$largest" \
        $out/share/pixmaps/press.freedom.dangerzone.png
    fi
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Take potentially dangerous PDFs, office documents, or images and convert them to safe PDFs";
    homepage = "https://dangerzone.rocks";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ dstark ];
    mainProgram = "dangerzone";
    platforms = lib.platforms.linux;
  };
})
