{
  fetchFromGitHub,
  lib,
  nix-update-script,
  rustPlatform,
}:

rustPlatform.buildRustPackage {
  pname = "uefisettings";
  version = "0.1.6-unstable-2026-11-11";

  src = fetchFromGitHub {
    owner = "linuxboot";
    repo = "uefisettings";
    rev = "2c8449282bc07207b507a07b946e9746243fa103";
    hash = "sha256-NPcA6xWUuPocr8JHoCsOgUKmBzA04uBCDSYtgFATQEw=";
  };

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch=main" ]; };

  cargoHash = "sha256-K9jaUZTbnj3PAqI77Xkk1mmodTFWCw4eZ/MoDAFPlF0=";

  checkFlags = [
    # Expects filesystem access to /proc and rootfs
    "--skip=hii::efivarfs::tests::test_get_current_mount_flags_for_proc"
    "--skip=hii::efivarfs::tests::test_get_current_mount_flags_for_root"
    # Expects FHS
    "--skip=ilorest::blobstore::Transport"
    "--skip=ilorest::chif::IloRestChif"
    # Asserts an older Rust stdlib error string for integer overflow
    "--skip=hii::firmware_memory::tests::read_runtime_map_fails_on_a_bad_map"
    # Creates a non-UTF-8 filename, failing with EILSEQ on utf8only filesystems (e.g. ZFS)
    "--skip=hii::efivarfs::tests::efivar_names_list_a_name_with_a_surrogate"
  ];

  meta = {
    description = "CLI tool to read/get/extract and write/change/modify BIOS/UEFI settings";
    homepage = "https://github.com/linuxboot/uefisettings";
    license = lib.licenses.bsd3;
    mainProgram = "uefisettings";
    maintainers = with lib.maintainers; [ surfaceflinger ];
    platforms = lib.platforms.linux;
  };
}
