{
  description = "Aeri, a native YouTube Music client";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = fn: nixpkgs.lib.genAttrs supportedSystems (system: fn system);
      pkgs = system: nixpkgs.legacyPackages.${system};
    in
    {
      packages = forAllSystems (system: {
        # The app from this checkout: main, or the stable or nightly branch
        # when the flake URL names one (github:grapedjuice/aeri/stable).
        aeri = (pkgs system).callPackage ./linux/package.nix { };
        # The package's name before the app was renamed: the same as aeri,
        # with a warning to switch to aeri.
        ytm-rs = (pkgs system).lib.warn "ytm-rs is now aeri: use packages.${system}.aeri (or default) in the future" self.packages.${system}.aeri;
        default = self.packages.${system}.aeri;
      });
      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/ytm-rs";
        };
        aeri = {
          type = "app";
          program = "${self.packages.${system}.aeri}/bin/ytm-rs";
        };
        ytm-rs = (pkgs system).lib.warn "ytm-rs is now aeri: use apps.${system}.aeri (or default) in the future" self.apps.${system}.aeri;
      });
      devShells = forAllSystems (system: {
        default = (pkgs system).mkShell {
          packages = with (pkgs system); [
            stdenv
            rustc
            cargo
            cargo-auditable
            clippy
            pkg-config
            wrapGAppsHook3

            webkitgtk_4_1
            gtk3
            cairo
            gdk-pixbuf
            libsoup_3
            glib
            openssl
            dbus
            alsa-lib
          ];
          # The shell's OpenSSL, not the copy other Linux builds compile in (Cargo.toml).
          OPENSSL_NO_VENDOR = "1";
          LD_LIBRARY_PATH = (pkgs system).lib.makeLibraryPath (
            with (pkgs system);
            [
              wayland
              libxkbcommon
              vulkan-loader
              libGL
              libx11
              libxcursor
              libxrandr
            ]
          );
        };
      });
    };
}
