{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "nova-password";
  version = "0.5.12";

  src = fetchFromGitHub {
    owner = "sapcc";
    repo = "nova-password";
    tag = "v${finalAttrs.version}";
    hash = "sha256-imVRFs5ldo5Dkmq//BKz5W3stwLfeTmasWxx8B/SoO8=";
  };

  vendorHash = "sha256-slxpYkCnCEas8PicfOkFE/mO2DdlOzLlV82G1Wi0Kyw=";

  meta = {
    description = "Decrypt the admin password generated for the VM in OpenStack";
    homepage = "https://github.com/sapcc/nova-password";
    license = lib.licenses.asl20;
    mainProgram = "nova-password";
    maintainers = with lib.maintainers; [ vinetos ];
    platforms = lib.platforms.all;
  };
})
