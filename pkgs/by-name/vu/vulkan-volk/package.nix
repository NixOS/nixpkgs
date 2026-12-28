{
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  runCommandCC,
  cmake,
  vulkan-headers,
  vulkan-loader,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "volk";
  version = "1.4.363.0";

  src = fetchFromGitHub {
    owner = "zeux";
    repo = "volk";
    rev = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-bewo8ZLkNrM9ja5QdXzfdcPaakKtDH0uV8TtGSTv/Q8=";
  };

  patches = [
    # Android is excluded because it has its own Vulkan loader, see
    # https://github.com/KhronosGroup/Vulkan-Loader/blob/main/README.md
    (replaceVars ./hardcode-libvulkan-path.patch {
      vulkan-loader = lib.getLib vulkan-loader;
    })
  ];

  nativeBuildInputs = [ cmake ];
  buildInputs = [ vulkan-headers ];

  cmakeFlags = [ "-DVOLK_INSTALL=1" ];

  passthru.tests = {
    initialize =
      runCommandCC "vulkan-volk-initialize-test"
        {
          buildInputs = [
            finalAttrs.finalPackage
            vulkan-headers
          ];
        }
        ''
          $CC ${./test.c} -lvolk -o test
          ./test
          touch $out
        '';
  };

  meta = {
    description = "Meta loader for Vulkan API";
    homepage = "https://github.com/zeux/volk";
    platforms = lib.platforms.all;
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ k900 ];
  };
})
