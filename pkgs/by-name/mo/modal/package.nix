{ lib, python3Packages }:

python3Packages.toPythonApplication (
  python3Packages.modal.overridePythonAttrs (oldAttrs: {
    dependencies = oldAttrs.dependencies ++ (lib.concatAttrValues oldAttrs.optional-dependencies);
  })
)
