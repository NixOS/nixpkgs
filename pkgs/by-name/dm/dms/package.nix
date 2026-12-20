{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "dms";
  version = "1.9.1";

  src = fetchFromGitHub {
    owner = "anacrolix";
    repo = "dms";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0VYpy1iFdUOPMCiSnpA/HWRy0kH30DG+dNWD/Lwi2b8=";
  };

  vendorHash = "sha256-4UqPdHDej9KWhwaAsxr5989X6DkNimXbnhLvqgRgKhI=";

  meta = {
    homepage = "https://github.com/anacrolix/dms";
    description = "UPnP DLNA Digital Media Server with basic video transcoding";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.claes ];
    platforms = lib.platforms.linux;
    mainProgram = "dms";
  };
})
