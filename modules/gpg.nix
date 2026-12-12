{ pkgs, ... }:
let
  # nixpkgs's cargo-setup-hook forces LIBGIT2_NO_VENDOR=1, but the libgit2-sys
  # version ripasso-cursive is pinned to (1.8.1) rejects nixpkgs's libgit2 (1.9.7).
  # Force it to vendor/build its own bundled libgit2 instead, like amp does.
  ripasso-cursive = pkgs.ripasso-cursive.overrideAttrs (old: {
    preBuild = (old.preBuild or "") + ''
      export LIBGIT2_NO_VENDOR=0
    '';
  });
in
{
  services.dbus.packages = [ pkgs.gcr_3 ];

  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
    tctiEnvironment.enable = true;
  };

  environment.systemPackages = with pkgs; [
    tpm2-tools
    gnupg
    gopass
    gopass-jsonapi
  ] ++ [ ripasso-cursive ];

  programs.browserpass.enable = true;

  users.extraUsers.bag.extraGroups = [ "tss" ];

  home-manager.sharedModules = [
    ({ ... }: {
      programs.password-store = {
        enable = true;
        package = pkgs.pass.override { waylandSupport = true; dmenuSupport = true; };
        settings = { };
      };

      programs.gpg = {
        enable = true;
        mutableKeys = true;
        mutableTrust = true;
        publicKeys = [
          { source = ../gpg/farting-unicorn.asc; trust = "ultimate"; }
          { source = ../gpg/josephine.asc; trust = "ultimate"; }
          { source = ../gpg/mruediger.asc; trust = "ultimate"; }
          { source = ../gpg/yubikey.asc; trust = "ultimate"; }
        ];
      };

      services.gpg-agent = {
        enable = true;
        enableSshSupport = true;
        pinentry.package = pkgs.pinentry-gnome3;
        enableScDaemon = true;
        grabKeyboardAndMouse = false;
        extraConfig = ''
          allow-emacs-pinentry
          allow-loopback-pinentry
        '';
      };
    })
  ];

}
