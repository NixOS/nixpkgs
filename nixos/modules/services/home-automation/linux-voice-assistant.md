# Linux Voice Assistant {#module-services-linux-voice-assistant}

[Linux Voice Assistant](https://github.com/OHF-Voice/linux-voice-assistant) is a voice satellite for Home Assistant that speaks the ESPHome protocol.

## Basic usage {#module-services-linux-voice-assistant-basic-usage}

```nix
{
  services.linux-voice-assistant = {
    enable = true;
    name = "Kitchen";
    openFirewall = true;
  };
}
```

Home Assistant discovers the device via mDNS, or you can add it manually using the port set in `services.linux-voice-assistant.port`.

## Audio setup {#module-services-linux-voice-assistant-audio}

The service records and plays audio through a PulseAudio-compatible sound server, which is not configured by the module.
It has to be reachable by the service user.

### System-wide sound server {#module-services-linux-voice-assistant-audio-system-wide}

Run PulseAudio or PipeWire system-wide, add the service user to the group that grants access to it, and point the service at the socket:

```nix
{
  services.pipewire = {
    enable = true;
    systemWide = true;
    pulse.enable = true;
  };

  users.users.linux-voice-assistant.extraGroups = [ "pipewire" ];
  # With a system-wide PulseAudio, use the `pulse-access` group instead.

  systemd.services.linux-voice-assistant.environment.PULSE_SERVER = "unix:/run/pulse/native";
}
```

### Sound server of a desktop session {#module-services-linux-voice-assistant-audio-session}

To use the sound server of a user session, run the service as that user and point it at the user's socket:

```nix
{
  services.linux-voice-assistant.user = "alice";

  systemd.services.linux-voice-assistant.environment.PULSE_SERVER =
    "unix:/run/user/1000/pulse/native";
}
```

Replace `1000` with the uid of `alice`.
The socket only exists while the user has a session or lingering is enabled (`users.users.alice.linger = true`).
Until then the service keeps restarting.

## Wake words {#module-services-linux-voice-assistant-wake-words}

Home Assistant comes with a number of bundled wake words and installs them on all satellites.
To use custom wake words on a satellite, configure them in `services.linux-voice-assistant.wakeWords` by providing the `model` and `manifest`.
This disables the bundled wake words, unless you specifically add an entry for them here.

In the example below, `hey_jarvis` is a bundled wake word, and `computer` is a custom one.

```nix
{
  services.linux-voice-assistant = {
    wakeWords = {
      hey_jarvis = { };
      computer = {
        model = ./computer.tflite;
        manifest = ./computer.json;
      };
    };
  };
}
```
