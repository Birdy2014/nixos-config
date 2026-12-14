{ config, ... }:

{
  services.immich = {
    enable = true;
    port = 2283;
    mediaLocation = "/zpool/encrypted/immich";
  };

  users.users.immich.extraGroups = [
    "video"
    "render"
  ];

  my.proxy.domains.immich = {
    proxyPass = with config.services.immich; "http://${host}:${toString port}";
    proxyWebsockets = true;
    clientMaxBodySize = "50000M";
  };

  # TODO: Remove after https://github.com/NixOS/nixpkgs/pull/601538 is merged
  nixpkgs.overlays = [
    (_: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_: pyPrev: {
          openexr = pyPrev.openexr.overridePythonAttrs {
            postPatch = ''sed -i 's/==[^"]*"/"/g' pyproject.toml'';
          };
        })
      ];
    })
  ];
}
