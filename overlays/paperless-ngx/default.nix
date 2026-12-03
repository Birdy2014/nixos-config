final: prev: {
  paperless-ngx = prev.paperless-ngx.overrideAttrs {
    # Workaround for https://github.com/NixOS/nixpkgs/issues/361006
    doInstallCheck = false;

    postInstall = ''
      cp ${./settings_ldap.py} $out/lib/paperless-ngx/src/paperless/settings_ldap.py
    '';
  };
}
