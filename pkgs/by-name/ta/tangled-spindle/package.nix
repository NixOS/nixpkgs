{
  lib,
  stdenv,
  buildGoModule,
  fetchFromTangled,
  callPackage,
  sqlite,
  gitMinimal,
  nix-update-script,
  nixosTests,
}:

let
  hydrant-ffi = callPackage ./hydrant-ffi.nix { };
in
buildGoModule (finalAttrs: {
  pname = "tangled-spindle";
  version = "1.20.2";
  __structuredAttrs = true;

  src = fetchFromTangled {
    did = "did:plc:j5hmlfdrwkvtxm7cjmu7j2is";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k5qfFx6arXOLVx1lVnzSVZtUfaUL87HK6mlVwbRJ2/Y=";
  };

  vendorHash = "sha256-+z6TXz7OOK6RLVfHj/abEZeb+vd6fkhMlfAfZPbNTSU=";

  subPackages = [ "cmd/spindle" ];

  # Link against the system sqlite instead of the one bundled with go-sqlite3
  tags = [ "libsqlite3" ];

  buildInputs = [
    hydrant-ffi
    sqlite
  ];

  # hydrant-ffi is a static library whose own dependencies are left to the final link.
  # Its sha2-asm objects lack a .note.GNU-stack section, which would otherwise give ELF
  # binaries an executable stack and make thread creation fail under MemoryDenyWriteExecute
  env.CGO_LDFLAGS = toString (
    [
      "-lcrypto-awslc"
      "-lzstd"
    ]
    ++ lib.optionals stdenv.hostPlatform.isElf [
      "-Wl,-z,noexecstack"
    ]
  );

  ldflags = [
    "-s"
    "-w"
  ];

  nativeCheckInputs = [ gitMinimal ];

  passthru = {
    inherit hydrant-ffi;
    tests.nixos = nixosTests.tangled-spindle;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^v(\\d+\\.\\d+\\.\\d+)$"
      ];
    };
  };

  meta = {
    description = "CI runner for Tangled, the code hosting platform based on ATProto";
    homepage = "https://tangled.org/tangled.org/core";
    changelog = "https://tangled.org/tangled.org/core/tags/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ esteve ];
    mainProgram = "spindle";
    platforms = lib.platforms.unix;
  };
})
