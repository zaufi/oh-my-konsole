#!/usr/bin/env bats

setup()
{
    bats_require_minimum_version 1.5.0
    bats_load_library bats-support
    bats_load_library bats-assert
    script="$BATS_TEST_DIRNAME/../oh-my-konsole.sh"
    tool_bin="$BATS_TEST_TMPDIR/bin with spaces"
    mkdir -p "$tool_bin" "$BATS_TEST_TMPDIR/home"
}

run_interactive_shell()
{
    run --separate-stderr env -u BASH_ENV -u ENV \
        HOME="$BATS_TEST_TMPDIR/home" XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/home" \
        PATH="$tool_bin" KONSOLE_DBUS_SESSION=/test \
        /bin/bash --noprofile --norc -ic "$1" _ "$script"
}

make_tool()
{
    cat >"$tool_bin/$1" <<'SCRIPT'
#!/bin/bash
printf 'tool:%s\n' "${0##*/}"
printf 'arg:%s\n' "$@"
SCRIPT
    chmod +x "$tool_bin/$1"
}

@test "does not define wrappers for unavailable commands" {
    # Expand variables only in the child interactive shell.
    # shellcheck disable=SC2016
    run_interactive_shell '
        source "$1"
        for name in docker ssh vagrant su sudo; do
            if declare -F "$name" >/dev/null; then printf "%s\n" "$name"; fi
        done
    '
    assert_success
    assert_output ""
}

@test "defines wrappers only for commands on PATH" {
    make_tool docker
    make_tool vagrant
    # Expand variables only in the child interactive shell.
    # shellcheck disable=SC2016
    run_interactive_shell '
        source "$1"
        for name in docker ssh vagrant su sudo; do
            if declare -F "$name" >/dev/null; then printf "%s\n" "$name"; fi
        done
    '
    assert_success
    assert_output $'docker\nvagrant'
}

@test "wrappers use PATH binaries and preserve arguments and color changes" {
    for name in docker ssh vagrant su sudo; do
        make_tool "$name"
    done
    # Expand variables only in the child interactive shell.
    # shellcheck disable=SC2016
    run_interactive_shell '
        source "$1"
        _omk_set_konsole_color_scheme() { printf "scheme:%s\n" "$1"; }
        OMK_DEFAULT_SCHEME=default
        OMK_DOCKER_SCHEME=docker
        OMK_SSH_SCHEME=ssh
        OMK_ROOT_SCHEME=root
        docker run "two words"
        ssh "host name"
        vagrant ssh "vm name"
        su - "user name"
        sudo "some command"
    '
    assert_success
    assert_output $'scheme:docker\ntool:docker\narg:run\narg:two words\nscheme:default\nscheme:ssh\ntool:ssh\narg:host name\nscheme:default\nscheme:ssh\ntool:vagrant\narg:ssh\narg:vm name\nscheme:default\nscheme:root\ntool:su\narg:-\narg:user name\nscheme:default\nscheme:root\ntool:sudo\narg:some command\nscheme:default'
}
