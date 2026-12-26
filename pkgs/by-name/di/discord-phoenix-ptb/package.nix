{
  discord-phoenix,
  commandLineArgs ? [ ],
  ...
}@args:

discord-phoenix.override (
  {
    pname = "discord-phoenix-ptb";
    channel = "ptb";
    inherit commandLineArgs;
  }
  // removeAttrs args [ "discord-phoenix" ]
)
