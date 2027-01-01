# Prepare the m365 environment for one command. **Sourced, never executed.**
#
# `with-plugin m365 …` sources this just before the command runs — and so does the
# bare `m365` where the direct command is switched on, which is the same thing —
# and run.sh sources it too, so there is one definition of "the plugin's
# environment" however a command arrives.
#
# The rules for a script that is sourced into somebody else's shell:
#   - it **runs nothing**: it prepares, and whoever sourced it runs the command;
#   - it uses `return`, never `exit`;
#   - what the command needs is **exported** — a plain variable or a function
#     does not reach a program that is exec'd;
#   - it does not `cd`: where the command runs is the caller's business.
#
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/lib.sh"
require_m365 || return 1

# Nothing is watching a command run by the agent, so a CLI prompt would hang it
# until the timeout. Fail on a missing required option instead.
export CLIMICROSOFT365_PROMPT=false

# **Drop the certificate before the command runs.** A command needs the *stored
# connection* — the CLI copied the certificate into its own connection store when
# an administrator pressed Authenticate — never the certificate and password that
# made it. With these gone, a command that prints its environment has nothing to
# leak. (auth.sh does not source this file, so sign-in still has them.)
unset CLIMICROSOFT365_CERTIFICATE_BASE64 CLIMICROSOFT365_CERTIFICATE_PASSWORD
