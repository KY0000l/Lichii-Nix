{
  description = "Lichii nightly PGO AppImage for x86_64 Linux";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      package = pkgs:
        let
          pin = builtins.fromJSON (builtins.readFile ./nightly.json);
          pname = "lichii";
          version = "nightly-${pin.date}-${builtins.substring 0 8 pin.sha256}";
          base = "https://github.com/zortos293/Lichii/releases/download";
          asset = "lichii-linux-x86_64-pgo.AppImage";
          src = pkgs.fetchurl {
            name = asset;
            urls = [
              "${base}/nightly-${pin.date}/${asset}"
              "${base}/nightly/${asset}"
            ];
            inherit (pin) sha256;
          };
          contents = pkgs.appimageTools.extractType2 { inherit pname version src; };
        in pkgs.appimageTools.wrapType2 {
          inherit pname version src;
          extraPkgs = p: [ p.vulkan-loader p.libxkbcommon p.wayland p.libGL p.alsa-lib ];
          extraInstallCommands = ''
            install -Dm644 ${pkgs.makeDesktopItem {
              name = pname;
              desktopName = "Lichii";
              exec = "lichii %f";
              icon = pname;
              categories = [ "Game" "Emulator" ];
            }}/share/applications/lichii.desktop $out/share/applications/lichii.desktop
            for icon in ${contents}/*.{png,svg}; do
              if test -f "$icon"; then
                install -Dm644 "$icon" "$out/share/pixmaps/lichii.''${icon##*.}"
                break
              fi
            done
          '';
          meta = {
            mainProgram = pname;
            platforms = [ "x86_64-linux" ];
            homepage = "https://github.com/zortos293/Lichii";
          };
        };
    in {
      packages.x86_64-linux = rec {
        lichii = package nixpkgs.legacyPackages.x86_64-linux;
        default = lichii;
      };
      overlays.default = final: prev: { lichii = package final; };
      nixosModules.default = { ... }: { nixpkgs.overlays = [ self.overlays.default ]; };
    };
}
