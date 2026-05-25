{ lib, ... }:
{
  /**
    Whether a value is a contract instance (an attrset with `request` and `result`).

    Useful when an option accepts both a contract type and a plain value
    (e.g. `types.oneOf [ types.path contractType ]` or `types.nullOr contractType`)
    and the consumer needs to branch on which was provided.

    lib.contract.isInstance :: a -> bool

    # Example

    ```nix
    if lib.contract.isInstance cfg.passwordFile
    then cfg.passwordFile.result.path
    else cfg.passwordFile
    ```
  */
  isInstance = v: lib.isAttrs v && v ? result;

  /**
    Internal. Make the consumer type of `config.contracts.<contract>.mkContract`.

    For each field of the `result` of the contract interface, set the default
    to the field at `path` in `results`. A field in `overrides.result` that sets
    `default` replaces the generated field. Other fields in `overrides.result`
    extend the generated field.

    lib.contract._mkContractAt :: { contract, contractName, results } -> [ str ] -> attrs -> optionType
  */
  _mkContractAt =
    {
      contract,
      contractName,
      results,
    }:
    path: overrides:
    let
      pathText = lib.showAttrPath path;
      userResult = overrides.result or { };
      leaf =
        let
          v = lib.attrByPath path null results;
        in
        if v == null then
          throw "contracts.${contractName}: `results.${pathText}` does not exist. Make sure that the path given to `mkContract` is the path of the option in `contracts.${contractName}.want`."
        else
          v;
      generated = k: {
        default = leaf.${k};
        defaultText = lib.literalExpression "config.contracts.${contractName}.results.${pathText}.${k}";
      };
    in
    contract._mkContract (
      overrides
      // {
        result =
          userResult
          // lib.mapAttrs (
            k: _:
            if (userResult.${k} or { }) ? default then
              userResult.${k}
            else
              generated k // userResult.${k} or { }
          ) contract.interface.result;
      }
    );
}
