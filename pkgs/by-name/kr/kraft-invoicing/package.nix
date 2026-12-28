{
  lib,
  fetchFromGitHub,
  libgit2,
  kdePackages,
  stdenv,
  cmake,
  python3,
  nix-update-script,
}:
let
  pythonEnv = python3.withPackages (
    p: with p; [
      weasyprint
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "kraft-invoicing";
  version = "2.1.0";
  src = fetchFromGitHub {
    owner = "dragotin";
    repo = "kraft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mrgzlqJfr7QLFku1DaDpv5L6v9KCXWTBKQQJnDBQMEc=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    kdePackages.wrapQtAppsHook
  ];

  buildInputs =
    with kdePackages;
    [
      extra-cmake-modules
      kio
      kidletime
      kxmlgui
      kcmutils
      libplasma
      plasma5support
      kcontacts
      ktexttemplate
      akonadi
      akonadi-contacts
    ]
    ++ [ libgit2 ];

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ pythonEnv ])
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    license = lib.licenses.gpl2Plus;
    homepage = "https://volle-kraft-voraus.de";
    description = "Kraft helps to handle your daily quotes and invoices in your small business.";
    maintainers = [ lib.maintainers.dshatz ];
    mainProgram = "kraft";
  };
})
