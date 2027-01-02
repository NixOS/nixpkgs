{
  discord-electron,
  ...
}@args:

discord-electron.override ({ pname = "discord-canary"; } // removeAttrs args [ "discord-electron" ])
