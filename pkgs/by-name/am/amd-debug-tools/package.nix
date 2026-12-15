{
  acpica-tools,
  ethtool,
  fetchgit,
  lib,
  libdisplay-info,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "amd-debug-tools";
  version = "0.3.2";
  pyproject = true;

  src = fetchgit {
    url = "https://git.kernel.org/pub/scm/linux/kernel/git/superm1/amd-debug-tools.git";
    tag = finalAttrs.version;
    hash = "sha256-W0EvYzOBLngxFpoE86t1fowuTIp+jM5bxe64d3SRaoo=";
  };

  build-system = with python3Packages; [
    setuptools
    setuptools-scm
  ];

  dependencies = with python3Packages; [
    dbus-fast
    jinja2
    matplotlib
    packaging
    pandas
    plotly
    pyudev
    seaborn
    tabulate
    textual
  ];

  # Not available in nixpkgs as of 2025-11-15.
  pythonRemoveDeps = [
    "cysystemd"
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      acpica-tools
      ethtool
      libdisplay-info
    ])
  ];

  # Tests require hardware-specific features
  doCheck = false;

  meta = {
    description = "Debug tools for AMD systems";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/superm1/amd-debug-tools.git";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ samuela ];
    platforms = lib.platforms.linux;
    mainProgram = "amd-s2idle";
  };
})
