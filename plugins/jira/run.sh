#!/usr/bin/env bash
# Run one command line with Jira credentials in place. It arrives in the
# environment (PLUGIN_COMMAND) and on stdin as JSON — never on this script's
# command line — and is executed **as written**. That verbatim contract is what
# lets the guideline document the real REST API rather than a translation nobody
# can debug through.
#
# This is the older way in. `with-plugin` sources activate.sh itself and runs the
# command directly, without this script; what still starts it is the `run-plugin`
# tool and a server from before `with-plugin`. It prepares the environment the
# very same way — by sourcing activate.sh — so the two cannot drift.
#
# Nothing here decides where the command runs: that is the caller's.
set -uo pipefail
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "$0")}/activate.sh" || exit $?

command_text="${PLUGIN_COMMAND:-}"
if [ -z "$command_text" ]; then
  echo "No command given. See GUIDELINE.md for the Jira REST API vocabulary." >&2
  exit 2
fi

# Run the command under default shell semantics, not this script's: `pipefail`
# would turn `… | head -5` into exit 141 (SIGPIPE) and report a command that did
# exactly what was asked as a failure.
set +u +o pipefail

# `eval` because a command is a command: a JQL query and a JSON body are full of
# spaces and quotes, and word-splitting them would break every one of them.
eval "$command_text"
