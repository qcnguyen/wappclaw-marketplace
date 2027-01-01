# Prepare the agent-browser environment for one command. **Sourced, never executed.**
#
# `with-plugin agent-browser …` sources this just before the command runs — and
# so does the bare `agent-browser` where the direct command is switched on, which
# is the same thing — and run.sh sources it too, so there is one definition of
# "the plugin's environment" however a command arrives.
#
# The rules for a script that is sourced into somebody else's shell: it **runs
# nothing** (it prepares; whoever sourced it runs the command), it uses `return`
# and never `exit`, it does not `cd`, and what the command needs is **exported** —
# a plain variable or a function does not reach a program that is exec'd.
#
# What it adds: the binary on PATH, the plugin's own HOME and socket namespace,
# and the sandbox decision — all from lib.sh.
#
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/lib.sh"
require_agent_browser || return 1

# **The command's `agent-browser` is the guard in guard/agent-browser**, which
# refuses `upgrade` and `install` (the plugin owns which CLI and Chrome are
# installed — see the guard itself) and hands everything else to the real CLI
# unchanged.
#
# It is a program on PATH rather than a check on the command's text, because a
# command no longer arrives as text: it may be an argument vector, a pipeline, or
# a script that calls `agent-browser` three levels down, and all of them resolve
# the name the same way. install.sh does not source this file, so a Reinstall
# still reaches the real CLI.
#
# lib.sh has just put the installed CLI first on PATH, so `command -v` finds the
# real one — unless this file was already sourced, in which case the answer it
# recorded then is kept.
if [ ! -x "${AGENT_BROWSER_REAL_BIN:-}" ]; then
  AGENT_BROWSER_REAL_BIN="$(command -v agent-browser)"
fi
export AGENT_BROWSER_REAL_BIN

agent_browser_guard_dir="${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/guard"
# A bundle's files arrive without the execute bit.
[ -x "$agent_browser_guard_dir/agent-browser" ] || chmod +x "$agent_browser_guard_dir/agent-browser" 2>/dev/null || true
case ":$PATH:" in
  *":$agent_browser_guard_dir:"*) ;;
  *) export PATH="$agent_browser_guard_dir:$PATH" ;;
esac
unset agent_browser_guard_dir
