# Lichii for NixOS

Packages the [upstream nightly](https://github.com/zortos293/Lichii/releases/tag/nightly) Linux x86-64 PGO AppImage with Nixpkgs appimageTools. No system-wide AppImage setup is needed. Upstream only ships standard builds for ARM64.

Try it with `nix run github:KY0000l/Lichii-Nix`.

## Install

Add this input to your system flake and include `lichii` in the outputs arguments.

```nix
inputs.lichii = {
  url = "github:KY0000l/Lichii-Nix";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Include the module in your existing `nixpkgs.lib.nixosSystem` call.

```nix
modules = [ lichii.nixosModules.default ./configuration.nix ];
```

In `configuration.nix` add the package to your existing list.

```nix
environment.systemPackages = with pkgs; [ lichii ];
```

If you construct pkgs yourself, add `lichii.overlays.default` to its overlays instead of importing the module. The direct output is `lichii.packages.x86_64-linux.lichii`.

## Updates

GitHub Actions checks the nightly asset every four hours and builds changed pins before committing. Use Actions → Lichii nightly → Run workflow to retry manually. The repository needs Actions write access to main.

Your system stays pinned until you update its lock file. Run these in your configuration directory, adjusting the host name.

```sh
nix flake update lichii
sudo nixos-rebuild switch --flake .#my-host
```

Use Nix for updates because the installed application is read-only. Upstream replaces builds during the day. The package tries the dated archive first and then the rolling URL, always checking SHA-256. Only the last build of a day may survive. If a previous build disappears and you get a hash mismatch, refresh the input after the next successful workflow run.
