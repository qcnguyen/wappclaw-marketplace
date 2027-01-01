# Prepare the sheetyapp environment for one command. **Sourced, never executed.**
#
# `with-plugin sheetyapp …` sources this just before the command runs — and so
# does the bare `shp` where the direct command is switched on, which is the same
# thing — and run.sh sources it too, so there is one definition of "the plugin's
# environment" however a command arrives.
#
# The rules for a script that is sourced into somebody else's shell: it **runs
# nothing** (it prepares; whoever sourced it runs the command), it uses `return`
# and never `exit`, it does not `cd`, and what the command needs is **exported** —
# a plain variable or a function does not reach a program that is exec'd.
#
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/lib.sh"
require_shp || return 1

# **The command's `shp` is the guard in guard/shp**, which refuses signing in and
# out (the sign-in is an administrator's — see the guard itself) and hands
# everything else to the real CLI unchanged.
#
# It is a program on PATH rather than a check on the command's text, because a
# command no longer arrives as text: it may be an argument vector, a pipeline, or
# a script that calls `shp` three levels down, and all of them resolve the name
# the same way. auth.sh and install.sh do not source this file, so an
# administrator's own sign-in still reaches the real CLI.
#
# lib.sh has just put the installed CLI first on PATH, so `command -v` finds the
# real one — unless this file was already sourced, in which case the answer it
# recorded then is kept.
if [ ! -x "${SHEETYAPP_SHP_BIN:-}" ]; then
  SHEETYAPP_SHP_BIN="$(command -v shp)"
fi
export SHEETYAPP_SHP_BIN

sheetyapp_guard_dir="${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/guard"
# A bundle's files arrive without the execute bit.
[ -x "$sheetyapp_guard_dir/shp" ] || chmod +x "$sheetyapp_guard_dir/shp" 2>/dev/null || true
case ":$PATH:" in
  *":$sheetyapp_guard_dir:"*) ;;
  *) export PATH="$sheetyapp_guard_dir:$PATH" ;;
esac
unset sheetyapp_guard_dir
