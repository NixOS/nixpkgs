{
  fetchFromGitHub,
  lib,
  nix-update-script,
  rustPlatform,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "3cpio";
  version = "0.14.1";

  src = fetchFromGitHub {
    owner = "bdrung";
    repo = "3cpio";
    tag = finalAttrs.version;
    hash = "sha256-s54LW5ZqmPFXw6obI2GrmtjQzAiPd/QFS1pu4Z3o6uI=";
  };

  cargoHash = "sha256-ZkIwW+YrsOOqqBhhJPcIyxSQQMzZiWXTMa2Spfi6IuU=";

  # Tests attempt to access arbitrary filepaths
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Manage initrd cpio archives";
    homepage = "https://github.com/bdrung/3cpio";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.jmbaur ];
    mainProgram = "3cpio";
    # broken due to signature mismatch in libc crate on darwin:
    # https://github.com/rust-lang/libc/issues/4360
    broken = stdenv.hostPlatform.isDarwin;
  };
})
