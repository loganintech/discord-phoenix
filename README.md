# discord-phoenix

Nix flake for [Discord Phoenix](https://discord.com/), Discord's Rust desktop client, on x86_64 Linux.

It packages the official Phoenix Linux build from Discord's update server and runs it in an FHS environment. Phoenix's own updater is disabled in this standalone build, so the version comes from `sources.json`. A scheduled GitHub Action (`update.nu`) refreshes that file from Discord's manifest every 6 hours.

Phoenix is in early access and needs Discord Nitro. The package is unfree.

## Usage

```nix
{
  inputs.discord-phoenix = {
    url = "github:loganintech/discord-phoenix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # then either
  nixpkgs.overlays = [ inputs.discord-phoenix.overlays.default ];
  environment.systemPackages = [ pkgs.discord-phoenix ];
  # or
  environment.systemPackages = [ inputs.discord-phoenix.packages.x86_64-linux.default ];
}
```

Run it once with `nix run github:loganintech/discord-phoenix`.

## Updating by hand

```sh
nix shell --inputs-from . nixpkgs#nushell -c nu update.nu
```
