{
  lib,
  fetchzip,
  froide,
  django-amenities ? froide.python.pkgs.django-amenities,
}:

let
  python = froide.python;

  dependencies = [
    django-amenities
  ]
  ++ (with python.pkgs; [
    geopy
    python-dateutil
    requests
  ]);
in
python.pkgs.buildPythonApplication (finalAttrs: {
  pname = "froide-animal";
  version = "0-unstable-2026-12-23";
  pyproject = true;

  src = fetchzip {
    url = "https://git.project-insanity.org/onny/froide-animal/archive/9b6444ee3362de8cbe473d75316f97ac973a6a14.tar.gz";
    hash = "sha256-u1LL75VioegG9rPygLBgFK9LGNwJCYRiRSngCV/bw2U=";
  };

  build-system = with python.pkgs; [ setuptools ];

  inherit dependencies;

  postInstall = ''
    cp -r froide_animal/templates froide_animal/static $out/${python.sitePackages}/froide_animal/
  '';

  passthru = {
    inherit python dependencies;
    pythonPath = python.pkgs.makePythonPath dependencies;
    froideApp = "froide_animal.apps.FroideAnimalConfig";
    froideUrls = "froide_animal.urls";
    froideInstalledApps = [ "django_amenities" ];
    froideSettings = "froide_animal.amenities";
  };

  meta = {
    description = "Froide app for requesting animal welfare inspection reports";
    homepage = "https://git.project-insanity.org/onny/froide-animal";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.onny ];
  };
})
