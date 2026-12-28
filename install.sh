#!/bin/bash
#
# Copyright 2018, Alex Turbov <i.zaufi@gmail.com>
#

_help_string=$(cat <<__EOF__
Usage: $0 OPTION
where an OPTION is one of
    -s,--system     system-wide install
    -u,--user       install to user's HOME

Environment:
    BINDIR         override the binary installation directory
    XDG_BIN_HOME   user binary directory (default: \$HOME/.local/bin)
                   system binaries default to /usr/bin
__EOF__
)

# Execute getopt
ARGS=$(getopt -o hsu -l help,system,user -n install.sh -- "$@")

# Check args
# shellcheck disable=SC2181
if [[ $? -ne 0 ]]; then
    echo "*** Error: Invalid argument"
    exit 1
fi

eval set -- "$ARGS"

if [[ -f /etc/os-release ]]; then
    # shellcheck source=/dev/null
    . /etc/os-release
fi

if [[ $NAME == 'Exherbo' ]]; then
    _dst_profile_d=bash/bashrc.d
else
    _dst_profile_d=profile.d
fi

# Now go through all the options
while true; do
    case "$1" in
        -h|--help)
            echo "$_help_string"
            shift
            exit 0
            ;;
        -s|--system)
            # TODO Use XDG_DATA_DIRS?
            _dst_bin_dir="${BINDIR:-/usr/bin}"
            _dst_data_dir=/usr/share/konsole
            _dst_sysconf_dir=/etc
            _dst_profile_d="${_dst_sysconf_dir}/${_dst_profile_d}"
            _dst_sample_config=/etc/conf.d/oh-my-konsole.sample
            shift
            ;;
        -u|--user)
            _dst_bin_dir="${BINDIR:-${XDG_BIN_HOME:-${HOME}/.local/bin}}"
            _dst_data_dir="${XDG_DATA_HOME:-${HOME}/.local/share}/konsole"
            _dst_sysconf_dir="${XDG_DATA_HOME:-${HOME}/.local/etc}"
            _dst_profile_d="${_dst_sysconf_dir}/${_dst_profile_d}"
            _dst_sample_config="${HOME}/.config/oh-my-konsole.conf"
            echo -e "\n*** NOTE: To activate color changer, add '. ${_dst_profile_d}/oh-my-konsole.sh' to your '~/.bashrc'\n"
            shift
            ;;
        --)
            shift
            break
            ;;
    esac
done

if [[ -z ${_dst_data_dir} ]]; then
    echo "*** Error: Can't detect a destination path"
    exit 1
fi

# TODO Check shopt

install -d "${DESTDIR}${_dst_data_dir}" || exit
for f in profile/* scheme/*; do
    _dst_file="${DESTDIR}${_dst_data_dir}/${f##*/}"
    if [[ -L ${f} ]]; then
        _link_target=$(readlink -- "${f}") || exit
        echo ln -sfnT -- "${_link_target}" "${_dst_file}"
        ln -sfnT -- "${_link_target}" "${_dst_file}" || exit
    else
        echo install -m 0644 -D "${f}" "${_dst_file}"
        install -m 0644 -D "${f}" "${_dst_file}" || exit
    fi
done

echo install -m 0644 -D conf.d/oh-my-konsole "${DESTDIR}${_dst_sample_config}"
install -m 0644 -D conf.d/oh-my-konsole "${DESTDIR}${_dst_sample_config}"

echo install -m 0644 -D oh-my-konsole.sh "${DESTDIR}${_dst_profile_d}/oh-my-konsole.sh"
install -m 0644 -D oh-my-konsole.sh "${DESTDIR}${_dst_profile_d}/oh-my-konsole.sh"

echo install -m 0755 -D run-konsole-demo.sh "${DESTDIR}${_dst_bin_dir}/run-konsole-demo"
install -m 0755 -D run-konsole-demo.sh "${DESTDIR}${_dst_bin_dir}/run-konsole-demo"
