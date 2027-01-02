{
  discord-phoenix,
  commandLineArgs ? [ ],
  ...
}@args:

discord-phoenix.override (
  {
    pname = "discord-phoenix-canary";
    channel = "canary";
    inherit commandLineArgs;
  }
  // removeAttrs args [ "discord-phoenix" ]
)
