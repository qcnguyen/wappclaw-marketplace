#!/usr/bin/env bash
# Run one m365 command line. It arrives in the environment (PLUGIN_COMMAND) and on
# stdin as JSON — never on this script's command line, so nothing a caller sends
# is visible in `ps`.
#
# This is the older way in. `with-plugin` sources activate.sh itself and runs the
# command directly, without this script; what still starts it is the `run-plugin`
# tool and a server from before `with-plugin`. It prepares the environment the
# very same way — by sourcing activate.sh — so the two cannot drift.
#
# The command is executed **as written**. That is the contract the guideline is
# built on: what the agent sends is what runs, so the guideline can document the
# real CLI rather than a translation nobody can debug through.
set -uo pipefail
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "$0")}/activate.sh" || exit $?

command_text="${PLUGIN_COMMAND:-}"
if [ -z "$command_text" ]; then
  echo "No command given. See GUIDELINE.md for the m365 command vocabulary." >&2
  exit 2
fi

# Default shell semantics for the agent's command: `pipefail` would turn a normal
# `… | head` (SIGPIPE, exit 141) into a failure, and `-u` would trip on its own
# unset variables.
set +u +o pipefail

# `eval` because a command is a command: SharePoint paths contain spaces
# constantly, and word-splitting them would break every one of them.
eval "$command_text"
