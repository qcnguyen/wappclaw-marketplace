# Prepare the Jira environment for one command. **Sourced, never executed.**
#
# `with-plugin jira …` sources this just before the command runs, and run.sh
# sources it too, so there is one definition of "the plugin's environment" however
# a command arrives.
#
# The rules for a script that is sourced into somebody else's shell: it **runs
# nothing** (it prepares; whoever sourced it runs the command), it uses `return`
# and never `exit`, it does not `cd`, and what the command needs is **exported** —
# a plain variable or a function does not reach a program that is exec'd.
#
# What it adds is only environment, which is the whole reason the plugin exists
# rather than the agent curling Jira itself:
#   - the credential, in a `.netrc` curl finds on its own, so `curl -n` is
#     authenticated and no token appears in the command or its output
#   - `$JIRA_BASE`, the gateway URL for this site, which is not guessable
#
# There is no command of the plugin's own to offer by name: the tool is `curl`,
# which every program on the machine shares, so commands reach this environment
# through the `with-plugin jira` prefix only.
#
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/lib.sh"
require_curl || return 1

jira_check_config || return 2
jira_resolve_base || return 1

# Rewritten per command, so a token rotated in the admin app takes effect on the
# next call rather than at the next Authenticate.
jira_write_netrc || {
  echo "Could not write the credential file for this command." >&2
  return 1
}

# Exported, because the command is a separate program: `$JIRA_BASE` is the one
# value it cannot guess, and `$JIRA_SITE_URL` is for links shown to a person.
export JIRA_BASE JIRA_CLOUD_ID
JIRA_SITE_URL="https://$(jira_host)"
export JIRA_SITE_URL

# **Drop the raw token before the command runs.** The command reaches Jira through
# the netrc, so it has no need of the token itself — and a command that dumps its
# own environment then leaks nothing.
unset JIRA_API_TOKEN
