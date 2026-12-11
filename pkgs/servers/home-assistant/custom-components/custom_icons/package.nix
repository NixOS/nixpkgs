{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "thomasloven";
  domain = "custom_icons";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.2";
=======
<<<<<<< HEAD
  version = "1.0.2";
=======
  version = "1.1.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.1.1";
=======
  version = "1.0.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "hass-custom_icons";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-RJ9lfEFzKIFacOkOBlpS+7YJjHFxxRNmOQtIxt0Z8ks=";
=======
<<<<<<< HEAD
    hash = "sha256-RJ9lfEFzKIFacOkOBlpS+7YJjHFxxRNmOQtIxt0Z8ks=";
=======
    hash = "sha256-xmpdwsSZO/3hFyQxZyE/JMWOZLkc+Ojs0NJ05HEWVBI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-xmpdwsSZO/3hFyQxZyE/JMWOZLkc+Ojs0NJ05HEWVBI=";
=======
    hash = "sha256-RJ9lfEFzKIFacOkOBlpS+7YJjHFxxRNmOQtIxt0Z8ks=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  meta = {
    description = "Home Assistant custom component for loading custom SVG icons";
    homepage = "https://github.com/thomasloven/hass-custom_icons";
    changelog = "https://github.com/thomasloven/hass-custom_icons/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Masrepus ];
  };
})
