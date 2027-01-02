{
  lib,
  fetchFromGitHub,
  makeWrapper,
  python3Packages,
  enableUsageTracking ? false,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "tftui";
  version = "0.14.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "idoavrah";
    repo = "terraform-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Up+PYu7NTOc7F+Ynu7fQL0c9p5mTRbIeYWS/YU66esQ=";
  };

  pythonRelaxDeps = [
    "posthog"
    "textual"
  ];

  nativeBuildInputs = [
    makeWrapper
  ];

  build-system = [ python3Packages.hatchling ];

  dependencies = with python3Packages; [
    posthog
    pyperclip
    requests
    rich
    textual
  ];

  pythonImportsCheck = [
    "tftui"
  ];

  postInstall = lib.optionalString (!enableUsageTracking) ''
    wrapProgram $out/bin/tftui \
      --add-flags "--disable-usage-tracking"
  '';

  meta = {
    description = "Textual UI to view and interact with Terraform state";
    homepage = "https://github.com/idoavrah/terraform-tui";
    changelog = "https://github.com/idoavrah/terraform-tui/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      cdepillabout
      wraithm
    ];
    mainProgram = "tftui";
  };
})
