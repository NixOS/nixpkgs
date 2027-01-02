{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "tyrquake";
  version = "0-unstable-2027-01-01";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "tyrquake";
    rev = "672a6a81e340756276a77a0e5a8ff61c3ad59c27";
    hash = "sha256-6in1BaBBOHXBeEcFY8Lab9CuwDGLeYdEZd7ag+yeK4Q=";
  };

  # Fix the black screen with the "gl" video driver of RetroArch, which leaves its shader in use
  postPatch = ''
    substituteInPlace common/hw_gl.c \
      --replace-fail "gl.Viewport(0, 0, gl_w, gl_h);" \
        "if (gl_mode != GLM_GLSL && gl.UseProgram) gl.UseProgram(0); gl.Viewport(0, 0, gl_w, gl_h);"
  '';

  makefile = "Makefile";

  meta = {
    description = "Port of TyrQuake to libretro";
    homepage = "https://github.com/libretro/tyrquake";
    license = lib.licenses.gpl2Plus;
  };
}
