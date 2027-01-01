#!/usr/bin/env bash
# Run one command line with Azure DevOps credentials in place. It arrives in the
# environment (PLUGIN_COMMAND) and on stdin as JSON — never on this script's
# command line — and is executed **as written**. That verbatim contract is what
# lets the guideline document real git rather than a translation nobody can debug
# through.
#
# This is the older way in. `with-plugin` sources activate.sh itself and runs the
# command directly, without this script; what still starts it is the `run-plugin`
# tool and a server from before `with-plugin`. It prepares the environment the
# very same way — by sourcing activate.sh — so the two cannot drift.
#
# **Nothing here decides where the command runs, and that is deliberate.** Where
# output belongs is the caller's knowledge, so there is no `cd`, no scratch
# directory of our own, and no setting.
set -uo pipefail
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "$0")}/activate.sh" || exit $?

command_text="${PLUGIN_COMMAND:-}"
if [ -z "$command_text" ]; then
  echo "No command given. See GUIDELINE.md for what this plugin can run." >&2
  exit 2
fi

# **Run the agent's command under default shell semantics, not this script's.**
# `set -u` and `pipefail` protect the code above; applied to the command they
# misreport it. `pipefail` is the sharp one: `git ls-remote … | head -3` kills git
# with SIGPIPE the moment head has enough, so the pipeline exits 141 and a command
# that did exactly what was asked is reported to the agent as a failure. Piping a
# long listing into `head` or `jq` is the normal shape of a git command, so this
# would have been wrong more often than right.
set +u +o pipefail

# `eval` because a command is a command. Branch names, project names and paths in
# this organisation contain spaces and percent-escapes constantly, and
# word-splitting them would break every one of them.
eval "$command_text"
