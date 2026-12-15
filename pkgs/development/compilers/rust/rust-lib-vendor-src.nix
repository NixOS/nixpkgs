{ symlinkJoin, rustLibSrc }:

symlinkJoin {
  name = "rust-lib-vendor-src";
  paths = [ (rustLibSrc + /vendor) ];
}
