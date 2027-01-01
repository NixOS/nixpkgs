{ callPackage, ... }@args:

callPackage ./. (
  args
  // {
    version = "3.4.12";
    hash = "sha256-TW7OQHUM41+iLj4bgiNxyYs0j8aJGoDa83lHL2aw7RI=";
  }
)
