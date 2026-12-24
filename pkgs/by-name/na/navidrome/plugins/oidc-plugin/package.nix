{
  lib,
  fetchFromGitHub,
  buildNavidromeGoPlugin,
}:

buildNavidromeGoPlugin (finalAttrs: {
  pname = "oidc-plugin";
  bundleName = "oidc-login";
  version = "0.0.2";

  src = fetchFromGitHub {
    owner = "navidrome";
    repo = "oidc-plugin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZGWuY3bh0eW/k5uEyPbKkk6N3FGbtdARsUp2+v9K5pI=";
  };

  vendorHash = "sha256-eIgQWLy17PsrQa19WiHGTPkB9NYS3fherahiWF9NA0A=";

  doCheck = true;

  meta = {
    changelog = "https://github.com/navidrome/oidc-plugin/releases/tag/v${finalAttrs.version}";
    description = "Sign in to Navidrome with OpenID Connect identity providers";
    homepage = "https://github.com/navidrome/oidc-plugin";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ Cameo007 ];
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
})
