# What is this


The main purpose of this package is to bring some fun to
KDE `konsole` ;-) It'll change the color scheme depending
on a running command. E.g. when you are `root` or running
SSH command or Docker container (that is what available
"out of the box").

The following color schemes are available:

- `OMKGreenOnBlack` is based on the `GreenOnBlack` shipped with
  `konsole`, with adjusted foreground and ANSI colors and 0.85 background opacity;
- `OMKDefault` is a symbolic link to `OMKGreenOnBlack`;
- `OMKRootShell`, `OMKDockerShell` and `OMKSSHShell` color
  schemes used when `su`/`sudo ...`, `docker run ...` and
  `ssh ...` command runs correspondingly. They differ from
  the default scheme only by the background color: dark red,
  yellow and blue.

All schemes target at least 3:1 contrast for faint (dim) foreground colors against
their configured background, before transparency. Normal ANSI black still matches
the background; faint black is gray so it remains visible. Desktop content behind
the translucent background can reduce readability. Explicit 256-color and RGB text
retain Konsole's existing dim behavior.


## How to install

Run the `install.sh` provided. Install to the user's `$HOME`:

    ./install.sh -u

or to the system:

    ./install.sh -s

The demo runner is installed as `run-konsole-demo` in `/usr/bin` for system installs or
`${XDG_BIN_HOME:-$HOME/.local/bin}` for user installs. Set `BINDIR` to override either
destination. `XDG_BIN_HOME` is supported as an extension to the XDG specification.

And for the Gentoo users, there is the [ebuild][1] for this package.

## Configuration


There is a trivial config file provided, so you can override
desired color schemes for any command.

## Running demos

`run-konsole-demo` opens a new Konsole or Yakuake tab and types comments,
commands, and key presses from a YAML file into it. It requires `dotool`, `yq` v4,
and `qdbus-qt6`. For example, save this as `demo.yaml`:

    - "Preparing the demo"
    - command: "echo hello"
      sleep: 0.5
    - command: "top"
      wait: false
      sleep: 3
    - key: "q"
    - key: "ctrl+l"

String steps are shorthand for `comment` steps and use the default delay.
Use an object such as `- comment: "Preparing the demo"` to set an explicit `sleep`.

A `key` step sends one or more space-separated `dotool` chords, such as `ctrl+l`,
`shift+pageup`, `x:exclam`, or `k:104` (see `man dotool` and
`dotool --list-keys`). All chords are checked before anything is typed.

Run `run-konsole-demo demo.yaml` from a Konsole or Yakuake terminal after
installation, or `bash ./run-konsole-demo.sh demo.yaml` from the repository. Keep
the new tab focused while the demo runs. After a command, the runner waits until
it has finished; comments and keys don't wait. Set `wait: false` to keep going
while an interactive program such as `top` runs, or `wait: true` to make a
comment or key step wait. Then the runner sleeps for the step's `sleep`. Comments
without `sleep` wait 10 seconds; set `KONSOLE_DEMO_DEFAULT_SLEEP` to change that
default. Commands and keys without `sleep` continue right away. Use `--help` for
usage details.

Commands starting with `asciinema record`, `asciinema rec`, or `asciinema session`
automatically switch command completion checks to the recorded shell's terminal.
The runner waits for that shell even with `wait: false`, then resumes watching the
original shell when recording ends. With `-c` or `--command` there is no recorded
shell, so such steps wait like any other command. Wrappers around `asciinema` and
a custom `session.command` in its config file are not supported.

The recorded shell looks idle while it still loads its startup files. Add a `sleep`
to the asciinema step to let the prompt appear before the next step is typed:

    - command: "asciinema rec demo.cast"
      sleep: 1
    - command: "echo hello"
    - command: "exit"

[1]: https://github.com/zaufi/zaufi-overlay/blob/master/kde-misc/oh-my-konsole/oh-my-konsole-scm.ebuild
