{
  discord-electron,
  ...
}@args:

discord-electron.override ({ pname = "discord-ptb"; } // removeAttrs args [ "discord-electron" ])
