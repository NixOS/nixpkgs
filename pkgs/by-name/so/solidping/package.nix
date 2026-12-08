{
  lib,
  buildGoModule,
  fetchurl,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "solidping";
  version = "0.67.1";

  # The release source tarball holds the built web assets and server/vendor,
  # so the build needs neither bun nor a vendorHash.
  src = fetchurl {
    url = "https://github.com/fclairamb/solidping/releases/download/v${finalAttrs.version}/solidping-${finalAttrs.version}-src.tar.gz";
    hash = "sha256-QO4NV/1emm542W1LYiSVYBP+5XNLm+BOoLXeXNKDGKw=";
  };

  sourceRoot = "solidping-${finalAttrs.version}/server";

  vendorHash = null;

  __structuredAttrs = true;

  subPackages = [ "." ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/fclairamb/solidping/server/internal/version.Version=${finalAttrs.version}"
  ];

  # The main package is the module github.com/fclairamb/solidping/server,
  # so Go names the binary "server".
  postInstall = ''
    mv $out/bin/server $out/bin/solidping
  '';

  # Tests need network access and a PostgreSQL server.
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Self-hosted uptime monitoring with status pages, incidents and on-call";
    homepage = "https://www.solidping.io";
    changelog = "https://github.com/fclairamb/solidping/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "solidping";
    maintainers = with lib.maintainers; [ fclairamb ];
    platforms = lib.platforms.unix;
  };
})
