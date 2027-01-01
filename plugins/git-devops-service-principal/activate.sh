# Put Azure DevOps credentials in place for one command. **Sourced, never executed.**
#
# `with-plugin git-devops-service-principal …` sources this just before the command runs, and run.sh
# sources it too, so there is one definition of "the plugin's environment" however
# a command arrives.
#
# The rules for a script that is sourced into somebody else's shell: it **runs
# nothing** (it prepares; whoever sourced it runs the command), it uses `return`
# and never `exit`, it does not `cd`, and what the command needs is **exported** —
# a plain variable or a function does not reach a program that is exec'd.
#
# What it adds is only environment, which is the whole reason the plugin exists
# rather than the agent shelling out:
#   - a freshly minted Azure DevOps access token, in git's config for the command
#   - the machine's credential helper neutralised, so nothing else answers first
#   - the commit identity, when this plugin has been given one
#
# There is no command of the plugin's own to offer by name: the tool is `git`,
# which every program on the machine shares, so commands reach this environment
# through the `with-plugin git-devops-service-principal` prefix only.
#
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/lib.sh"

azdo_check_config || return 2

# A token per command. It lives for an hour, which is longer than all but the
# largest clone, and nothing is written to disk — so there is no cache to go
# stale, no file to leak, and a rotated secret takes effect on the next command
# rather than whenever something happened to expire.
#
# The variable is named for this plugin on purpose: this file shares a shell with
# whoever sourced it, and a bare `token` could be somebody else's.
azdo_access_token=$(azdo_token 25) || {
  unset azdo_access_token
  return 1
}

# Exports GIT_CONFIG_COUNT / _KEY_n / _VALUE_n (and resolves which hosts to attach
# the credential to), so the command and every git subprocess inherit it.
azdo_export_git_env "$azdo_access_token"

# Nothing plugin-specific is put in front of the command: no helper function, no
# token variable, no vocabulary to learn. The command sees ordinary `git`, which
# happens to be authenticated. That is the whole product.

# **Drop the long-lived secret before the command runs.** The command needs the
# one-hour token, never the credential that mints it — so the blast radius of a
# command that dumps its own environment (or of a hostile command) is one hour of
# Azure DevOps access rather than the service principal itself.
unset azdo_access_token AZDO_CLIENT_SECRET
