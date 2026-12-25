def get-latest-commit [owner: string, repo: string] {
    http get $"https://api.github.com/repos/($owner)/($repo)/commits/HEAD" | get sha
}

def get-latest-release [owner: string, repo: string] {
    http get -e $"https://api.github.com/repos/($owner)/($repo)/releases/latest" | get -o tag_name
}

# Same hash fetchFromGitHub checks: the unpacked archive, in SRI form
def calculate-hash [owner: string, repo: string, rev: string] {
    let url = $"https://github.com/($owner)/($repo)/archive/($rev).tar.gz"
    nix store prefetch-file --json --unpack --name source $url | from json | get hash
}

def first-match [content: string, pattern: string] {
    $content | parse -r $pattern | get -o 0.value
}

def update-nix-file [file: string] {
    let content = (open --raw $file | decode utf-8)
    let owner = (first-match $content 'owner = "(?P<value>[^"]+)";')
    let repo = (first-match $content 'repo = "(?P<value>[^"]+)";')
    let version = (first-match $content 'version = "(?P<value>[^"]+)";')

    if $owner == null or $repo == null or $version == null {
        print $"Skipped ($file): not a GitHub package"
        return
    }

    # A package pinned to a commit follows the default branch, the rest follow releases
    let by_commit = $version =~ '^[0-9a-f]{40}$'
    let rev = if $by_commit { get-latest-commit $owner $repo } else { get-latest-release $owner $repo }
    if $rev == null {
        print $"Skipped ($file): ($owner)/($repo) has no releases"
        return
    }

    let new_version = if $by_commit { $rev } else { $rev | str replace -r '^v' '' }
    if $new_version == $version {
        print $"Up to date ($file)"
        return
    }

    # Only the first match of each: the package's own source comes before any other
    let hash = (calculate-hash $owner $repo $rev)
    mut updated = ($content
        | str replace -r 'version = "[^"]+";' $"version = \"($new_version)\";"
        | str replace -r 'rev = "[0-9a-f]{40}";' $"rev = \"($rev)\";"
        | str replace -r '\b(sha256|hash) = "[^"]+";' $"${1} = \"($hash)\";")

    if ($content | str contains "cargoLock = {") {
        let lock_url = $"https://raw.githubusercontent.com/($owner)/($repo)/($rev)/Cargo.lock"
        http get --raw $lock_url | save -f ($file | path dirname | path join "Cargo.lock")
    } else if ($content | str contains "cargoHash = ") {
        # The hash of the vendored crates is only known by building them
        $updated = ($updated | str replace -r 'cargoHash = "[^"]*";' 'cargoHash = "";')
        print $"($file): build it and set cargoHash to the hash nix reports"
    }

    $updated | save -f $file
    print $"Updated ($file) to ($new_version)"
}

def main [] {
    for file in (fd -e nix . pkgs | lines) {
        update-nix-file $file
    }
}
