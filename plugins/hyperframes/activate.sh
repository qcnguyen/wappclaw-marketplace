# Prepare the hyperframes environment for one command. **Sourced, never executed.**
#
# `with-plugin hyperframes …` sources this just before the command runs — and so
# does the bare `hyperframes` where the direct command is switched on, which is
# the same thing — and run.sh sources it too, so there is one definition of "the
# plugin's environment" however a command arrives.
#
# The rules for a script that is sourced into somebody else's shell: it **runs
# nothing** (it prepares; whoever sourced it runs the command), it uses `return`
# and never `exit`, it does not `cd`, and what the command needs is **exported** —
# a plain variable or a function does not reach a program that is exec'd.
#
# What it adds: the tools on PATH, the plugin's own HOME (Chrome, HeyGen sign-in)
# and `$HYPERFRAMES_SKILLS_DIR` — all from lib.sh and the install's env.sh.
#
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/lib.sh"
require_hyperframes || return 1

# **The command's `hyperframes` is the guard in guard/hyperframes**, which refuses
# signing in and out of HeyGen and the `skills` subcommands (see the guard itself)
# and hands everything else to the real CLI unchanged.
#
# It is a program on PATH rather than a check on the command's text, because a
# command no longer arrives as text: it may be an argument vector, a pipeline, or
# a script that calls `hyperframes` three levels down, and all of them resolve the
# name the same way. auth.sh and install.sh do not source this file, so an
# administrator's own sign-in still reaches the real CLI.
#
# lib.sh has just put the installed CLI first on PATH, so `command -v` finds the
# real one — unless this file was already sourced, in which case the answer it
# recorded then is kept.
if [ ! -x "${HYPERFRAMES_REAL_BIN:-}" ]; then
  HYPERFRAMES_REAL_BIN="$(command -v hyperframes)"
fi
export HYPERFRAMES_REAL_BIN

hyperframes_guard_dir="${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/guard"
# A bundle's files arrive without the execute bit.
[ -x "$hyperframes_guard_dir/hyperframes" ] || chmod +x "$hyperframes_guard_dir/hyperframes" 2>/dev/null || true
case ":$PATH:" in
  *":$hyperframes_guard_dir:"*) ;;
  *) export PATH="$hyperframes_guard_dir:$PATH" ;;
esac
unset hyperframes_guard_dir
