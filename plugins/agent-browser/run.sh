#!/usr/bin/env bash
# Run one command line. It arrives in PLUGIN_COMMAND (and as JSON on stdin) and is
# executed as written — the guideline documents the real agent-browser CLI, so
# what the agent sends is what runs.
#
# This is the older way in. `with-plugin` sources activate.sh itself and runs the
# command directly, without this script; what still starts it is the `run-plugin`
# tool and a server from before `with-plugin`. It prepares the environment the
# very same way — by sourcing activate.sh — so the two cannot drift. That
# includes the guard in front of the CLI (guard/agent-browser), which is why nothing
# here inspects the command.
set -uo pipefail
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "$0")}/activate.sh" || exit $?

command_text="${PLUGIN_COMMAND:-}"
if [ -z "$command_text" ]; then
  echo "No command given. See GUIDELINE.md for the agent-browser command vocabulary." >&2
  exit 2
fi

# Default shell semantics for the agent's command: `pipefail` would turn a normal
# `... | head` (SIGPIPE, exit 141) into a failure, and `-u` would trip on its own
# unset variables.
set +u +o pipefail
eval "$command_text"
