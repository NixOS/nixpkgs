{
  lib,
  stdenv,
  autoreconfHook,
  bashNonInteractive,
  cg3,
  fetchFromGitHub,
  fetchpatch,
  hfst,
  hfst-ospell,
  icu,
  libvoikko,
  makeWrapper,
  pkg-config,
  python3,
  zip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omorfi";
  version = "0.9.9";

  src = fetchFromGitHub {
    owner = "flammie";
    repo = "omorfi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UoqdwNWCNOPX6u1YBlnXUcB/fmcvcy/HXbYciVrMBOY=";
  };

  patches = [
    # allow building with python311.
    # patch is incorporated upstream and should be removed on the next update
    (fetchpatch {
      name = "python311.patch";
      url = "https://github.com/flammie/omorfi/commit/9736452ae6624060dbea0876a722c3731e776357.patch";
      hash = "sha256-Q4fi5HMmO0fq8YI833vgv2EYp//9Um/xFoRk28WrUMk=";
    })
  ];

  # Fix for omorfi-hyphenate.sh file not found error
  postInstall = ''
    ln -s $out/share/omorfi/{omorfi.hyphenate-rules.hfst,omorfi.hyphenate.hfst}
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    cg3
    hfst # hfst-lexc and other tools
    makeWrapper
    pkg-config
    python3
    python3.pkgs.hfst # AX_PYTHON_MODULE([libhfst])
    zip
    python3.pkgs.wrapPython
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of installed bash scripts
    python3.pkgs.hfst
    hfst-ospell
    libvoikko
  ];

  # Supplied pkg-config file doesn't properly expose these
  propagatedBuildInputs = [
    hfst
    icu
  ];

  # Wrap shell scripts so they find the Python scripts
  # omorfi.bash inexplicably fails when wrapped
  preFixup = ''
    wrapPythonProgramsIn "$out/bin" "$out ${python3.pkgs.hfst}"
    for i in "$out/bin"/*.{sh,bash}; do
      if [ $(basename "$i") != "omorfi.bash" ]; then
        wrapProgram "$i" --prefix "PATH" : "$out/bin/"
      fi
    done
  '';

  # Enable all features
  configureFlags = [
    "--enable-labeled-segments"
    "--enable-lemmatiser"
    "--enable-segmenter"
    "--enable-hyphenator"
    "ac_cv_path_HOSPELL=${lib.getExe' hfst-ospell "hfst-ospell"}"
  ];

  meta = {
    description = "Analysis for Finnish text";
    homepage = "https://github.com/flammie/omorfi";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ lurkki ];
  };
})
