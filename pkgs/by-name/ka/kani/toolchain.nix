# nixpkgs' rustc and cargo in one directory, laid out like a rustup toolchain.
{
  symlinkJoin,
  rustPackages,
}:

let
  inherit (rustPackages) rustc cargo rustPlatform;
in
symlinkJoin {
  name = "kani-rust-toolchain-${rustc.version}";
  paths = [
    rustc.unwrapped
    cargo
  ];
  # The std sources and their vendored crates, for `-Z build-std`.
  postBuild = ''
    mkdir -p $out/lib/rustlib/src/rust
    ln -s ${rustPlatform.rustLibSrc} $out/lib/rustlib/src/rust/library
  '';
  passthru = {
    inherit (rustc)
      version
      llvm
      targetPlatforms
      badTargetPlatforms
      ;
  };
}
