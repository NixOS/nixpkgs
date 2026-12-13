{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  impacket,
  ldap3-ad-auth,
  ldap3,
  nix-update-script,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "adidnsdump";
  version = "1.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dirkjanm";
    repo = "adidnsdump";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9RUixcQ8l9EqHZQ3Hy+80AtLX+xZ7fdYcINMq7jCg70=";
  };

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "1.5.0" "${finalAttrs.version}"
  '';

  build-system = [ setuptools ];

  dependencies = [
    impacket
    ldap3
    ldap3-ad-auth
  ];

  # Module has no test
  doCheck = false;

  pythonImportsCheck = [ "adidnsdump" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Active Directory Integrated DNS dumping by any authenticated user";
    homepage = "https://github.com/dirkjanm/adidnsdump";
    changelog = "https://github.com/dirkjanm/adidnsdump/releases/tag/v${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
