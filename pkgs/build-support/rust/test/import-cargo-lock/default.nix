{
  callPackage,
  maturin,
}:

# Build like this from nixpkgs root:
# $ nix-build -A tests.importCargoLock
{
  basic = callPackage ./basic { };
  basicDynamic = callPackage ./basic-dynamic { };
  gitDependency = callPackage ./git-dependency { };
  gitDependencyRev = callPackage ./git-dependency-rev { };
  gitDependencyRevNonWorkspaceNestedCrate =
    callPackage ./git-dependency-rev-non-workspace-nested-crate
      { };
  gitDependencyTag = callPackage ./git-dependency-tag { };
  gitDependencyBranch = callPackage ./git-dependency-branch { };
  gitDependencyCargoConfig = callPackage ./git-dependency-cargo-config { };
  maturin = maturin.tests.pyo3;
  v1 = callPackage ./v1 { };
  gitDependencyWorkspaceInheritance = callPackage ./git-dependency-workspace-inheritance {
    replaceWorkspaceValues = callPackage ../../replace-workspace-values.nix { };
  };
}
