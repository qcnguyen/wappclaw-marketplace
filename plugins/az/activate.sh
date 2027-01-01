# Prepare the az environment for one command. **Sourced, never executed.**
#
# `with-plugin az …` sources this just before the command runs — and so does the
# bare `az` where the direct command is switched on, which is the same thing —, and run.sh
# sources it too, so there is one definition of "the plugin's environment" however
# a command arrives.
#
# The rules for a script that is sourced into somebody else's shell: it **runs
# nothing** (it prepares; whoever sourced it runs the command), it uses `return`
# and never `exit`, it does not `cd`, and what the command needs is **exported** —
# a plain variable or a function does not reach a program that is exec'd.
#
# What it adds is only environment: the CLI's config dir pointed at this plugin's
# own (so its login and its azure-devops extension are the ones used), and prompts
# disabled so nothing can hang waiting for an answer nobody can give. Both come
# from lib.sh.
#
# shellcheck disable=SC1091
. "${PLUGIN_DIR:-$(dirname "${BASH_SOURCE[0]}")}/lib.sh"
require_az || return 1

# Re-login if the configured secret has changed since the stored login was made —
# a hash comparison in the common case, a login only when it actually differs.
az_ensure_login || true

# **Drop every service principal secret before the command runs.** The command
# needs the *stored login*, never the credential that created it — so a command
# that dumps its own environment leaks nothing. `AZURE_CLIENT_SECRET` is unset too:
# a server may have one in its ambient environment, and a command run through this
# plugin has no business seeing it either.
unset AZ_CLIENT_SECRET AZURE_CLIENT_SECRET
