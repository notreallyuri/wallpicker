{
  description = "wallpicker — visual wallpaper picker for Hyprland with native Wayland renderer and Quickshell UI";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (pkgs) lib;
          runtimeLibs = [
            pkgs.wayland
            pkgs.libGL
            pkgs.libglvnd
          ];
          runtimeBins = [
            pkgs.quickshell
            pkgs.wl-clipboard
          ];
        in
        {
          wallpicker = pkgs.rustPlatform.buildRustPackage {
            pname = "wallpicker";
            version = "0.1.0";

            src = lib.cleanSourceWith {
              src = self;
              filter = path: type: (baseNameOf path != "target") && (lib.cleanSourceFilter path type);
            };

            cargoLock = {
              lockFile = ./Cargo.lock;
            };

            cargoBuildFlags = [
              "-p"
              "wallpicker"
            ];

            # GPU playback tests need an EGL/Wayland display; run core unit tests in the sandbox.
            cargoTestFlags = [
              "-p"
              "wallpicker-core"
            ];

            nativeBuildInputs = [
              pkgs.pkg-config
              pkgs.makeWrapper
            ];

            buildInputs = runtimeLibs;

            postInstall = ''
              mkdir -p $out/share/wallpicker/ui
              cp -r quickshell/. $out/share/wallpicker/ui/

              install -Dm644 packaging/wallpicker.png \
                $out/share/icons/hicolor/512x512/apps/wallpicker.png
              install -Dm644 packaging/wallpicker.desktop \
                $out/share/applications/wallpicker.desktop
              substituteInPlace $out/share/applications/wallpicker.desktop \
                --replace-fail "Exec=wallpicker" "Exec=$out/bin/wallpicker"

              wrapProgram $out/bin/wallpicker \
                --set-default WALLPICKER_UI "$out/share/wallpicker/ui" \
                --suffix PATH : ${lib.makeBinPath runtimeBins} \
                --suffix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}
            '';

            meta = {
              description = "Visual wallpaper picker for Hyprland with native Wayland renderer and Quickshell UI";
              license = lib.licenses.mit;
              mainProgram = "wallpicker";
              platforms = lib.platforms.linux;
            };
          };

          default = self.packages.${system}.wallpicker;
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              rustc
              cargo
              clippy
              rustfmt
              rust-analyzer
              pkg-config
              quickshell
              wl-clipboard
              wayland
              libGL
              libglvnd
            ];
          };
        }
      );
    };
}
