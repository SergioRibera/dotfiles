export def ga [...paths: path] {
  if ($paths | length) == 0 {
    git add -A
  } else {
    git add ...$paths
  }
}

export def gc [comment: string, ...paths: path] {
  if ($paths | length) == 0 {
    git add -A
  } else {
    git add ...$paths
  }

  sc -m $comment
}

export def gm [...paths: path] {
  if ($paths | length) == 0 {
    git add -A
  } else {
    git add ...$paths
  }

  git commit --amend --no-edit
}

export def gundo [count?: int] {
  if ($count == null) {
    git reset --soft HEAD~1
  } else {
    git reset --soft $"HEAD~($count)"
  }
}

export def batdiff [...files: path] { diff ...$files | bat --language=diff }

export def get-output [reason: string] {
  if not ("XDG_SESSION_DESKTOP" in $env) {
    return []
  }
  let outputs = if $env.XDG_SESSION_DESKTOP == "sway" {
    swaymsg -r -t get_outputs | from json | each {|el| { name: $el.name, display: $"($el.id) (ansi purple)($el.name)(ansi reset) - (ansi blue)($el.make)(ansi reset)" }}
  } else {
    niri msg --json outputs | from json | values | each {|el| { name: $el.name, display: $"(ansi purple)($el.name)(ansi reset) - (ansi blue)($el.make)(ansi reset)" }}
  }
  $outputs | input list -d display --fuzzy $"Select Output \(($reason)):" | get name
}

export def mirror-screen [] {
  let outputMirror = get-output "Screen to Mirror";
  let output = get-output "Where Put";
  wl-mirror -c --fullscreen-output $output $outputMirror
}

def --env _direnv [] {
  # A nix shell opened by hand keeps its own environment; one loaded by direnv
  # sets IN_NIX_SHELL too, and has to be unloaded when leaving the directory.
  let manual_nix_shell = ("IN_NIX_SHELL" in $env) and ("DIRENV_DIFF" not-in $env)
  if (which direnv | is-empty) or $manual_nix_shell {
    return
  }

  let result = direnv export json | complete
  if $result.exit_code != 0 {
    print -e ($result.stderr | str trim)
  }

  let changes = $result.stdout | from json | default {} | transpose name value
  # direnv marks the variables to remove with null
  for change in ($changes | where value == null) {
    hide-env --ignore-errors $change.name
  }
  $changes | where value != null | reduce --fold {} {|it, acc| $acc | insert $it.name $it.value } | load-env
  $env.PATH = ($env.PATH | split row (char esep))
}

$env.config = {
  show_banner: false,
  history: {
      max_size: 100_000,
      sync_on_enter: true,
      file_format: "sqlite",
      isolation: false,
  }
  completions: {
    case_sensitive: false,
    quick: true,
    partial: true,
    algorithm: "fuzzy",
  }

  hooks: {
      env_change: {
          PWD: [ {|| _direnv } ]
      }
  }
}

# Appended, not assigned: the default list holds Tab (completion_menu), Ctrl+R, F1...
$env.config.keybindings ++= [
  {
    name: toggle_sudo
    modifier: control
    keycode: char_s
    mode: [emacs vi_insert vi_normal]
    event: {
        send: executehostcommand
        cmd: "let cmd = (commandline); commandline edit (if $cmd starts-with sudo { $cmd | str replace -r '^sudo ' '' } else { 'sudo ' ++ $cmd });"
    }
  }
]

source ./ggit.nu
