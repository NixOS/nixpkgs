{
  lib,
  python3,
  fetchPypi,
  fetchpatch,
  sassc,
  hyperkitty,
  postorius,
  nixosTests,
}:

with python3.pkgs;

buildPythonPackage (finalAttrs: {
  pname = "mailman_web";
  version = "0.0.9";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-3wnduej6xMQzrjGhGXQznfJud/Uoy3BDduukRJeahL8=";
  };

  patches = [
    (fetchpatch {
      name = "django-5.2.patch";
      url = "https://gitlab.com/mailman/mailman-web/-/commit/bf3eae03ba6ed416ff58e63ea30dd4b95f310e46.patch";
      includes = [ "pyproject.toml" ];
      hash = "sha256-NcXFXYJe3ve4qAGzOVZv9hBx4MTwxRtIYp1GRD1g0qw=";
    })
    # Replace settings deprecated in django-allauth >= 65.4 and >= 65.5.
    (fetchpatch {
      name = "allauth-login-methods.patch";
      url = "https://gitlab.com/mailman/mailman-web/-/commit/1af9f7c900c310b60ac17ae71e0cbb68ee97c0b9.patch";
      includes = [ "mailman_web/settings/mailman.py" ];
      hash = "sha256-k1BbqyU5xM+mkCwW6I/8lhrqtKWZCI9K2cCXvoVNsCQ=";
    })
    (fetchpatch {
      name = "allauth-signup-fields.patch";
      url = "https://gitlab.com/mailman/mailman-web/-/commit/3713b55989fbf0e5e79a6df64fd41cfdd3353262.patch";
      includes = [ "mailman_web/settings/mailman.py" ];
      hash = "sha256-4a736FCykzW4G4Gt41ycuyS5PrIfO1l8DMOyxQVpMOA=";
    })
  ];

  postPatch = ''
    # Upstream seems to mostly target installing on top of existing
    # distributions, and uses a path appropriate for that, but we are
    # a distribution, so use a state directory appropriate for a
    # distro package.
    substituteInPlace mailman_web/settings/base.py \
        --replace-fail /opt/mailman/web /var/lib/mailman-web
  '';

  nativeBuildInputs = [ pdm-backend ];
  propagatedBuildInputs = [
    hyperkitty
    postorius
    whoosh
  ];

  # Tries to check runtime configuration.
  doCheck = false;

  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [ sassc ])
  ];

  passthru.tests = { inherit (nixosTests) mailman; };

  meta = {
    homepage = "https://gitlab.com/mailman/mailman-web";
    description = "Django project for Mailman 3 web interface";
    mainProgram = "mailman-web";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      qyliss
      m1cr0man
    ];
  };
})
