{ lib, mkDerivation }:

mkDerivation {
  path = "gnu/lib/libexecinfo";
  extraPaths = [
    "gnu/llvm/libunwind"
    "gnu/llvm/libcxx"
    "gnu/lib/libcxx"
  ];

  libcMinimal = true;

  outputs = [
    "out"
    "man"
  ];

  meta = {
    description = "Stack backtrace library";
    license =
      with lib.licenses;
      AND [
        bsd2
        (WITH asl20 llvm-exception) # Includes LLVM libunwind objects
      ];
  };
}
