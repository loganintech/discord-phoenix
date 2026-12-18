#!/usr/bin/env nu

# Refresh sources.json from Discord's Phoenix update manifest; prints the new version, if any.
def main [--channel: string = "stable"] {
    let manifest_url = $"https://updates.discord.com/distributions/phoenix/manifests/latest?channel=($channel)&platform=linux&arch=x64"
    let full = (http get --raw $manifest_url | from json | get full)
    let version = ($full.host_version | each { into string } | str join ".")
    let sources = ($env.FILE_PWD | path join "sources.json")
    let current = (open $sources)

    if $current.version == $version {
        print $"discord-phoenix is up to date at ($version)"
        return
    }

    let hash = (nix hash convert --hash-algo sha256 --to sri $full.package_sha256 | str trim)
    {version: $version, url: $full.url, hash: $hash}
    | to json --indent 2
    | $"($in)\n"
    | save --force $sources
    print $"discord-phoenix ($current.version) -> ($version)"
}
