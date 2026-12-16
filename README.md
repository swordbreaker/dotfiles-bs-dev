# dotfiles-bs-dev

chezmoi dotfiles for the DCC dev containers: shell, editor, tools (mise) and
coding-agent settings. **No secrets in this repo**: they come from Proton
Pass at apply time.

## Use in a dev container

Set on the host (e.g. in `~/.zshrc`), before the container is created:

```sh
export DOTFILES_REPO=https://github.com/swordbreaker/dotfiles-bs-dev.git
```

The image (`ghcr.io/dcc-bs/dcc-docker-images/devcontainer`) runs
`chezmoi init --apply` on the first start and `chezmoi update` on every later
start.

## Secrets (Proton Pass)

One item, `env`, in the vault `Devcontainer` (both configurable in
`.chezmoidata.toml`). Every **custom field** of that item becomes an exported
environment variable named after the field, in `~/.config/zsh/secrets.zsh`
(sourced from `~/.zshenv`):

| Field | Used by |
| --- | --- |
| `CLAUDE_CODE_OAUTH_TOKEN` | Claude Code: create with `claude setup-token` (on the host) |
| `GH_TOKEN` | gh and git (fine-grained token, only the repos you need) |
| `ZAI_API_KEY`, … | omp (oh-my-pi) providers, any other tool |

Once per machine, inside the container (the pass-cli session is kept in a
docker volume):

```sh
# on the host: a token that can only read the Devcontainer vault
pass-cli personal-access-token create --name devcontainer --expiration 1y
pass-cli personal-access-token access grant --personal-access-token-name devcontainer --vault-name Devcontainer

# on the host (dcc-devcontainer): logs in inside the container + chezmoi apply
dccdev login
# or by hand, in the container:
pass-cli login --pat '<token>' && chezmoi apply && exec zsh
```

If a shell starts without secrets, `.zshrc` prints a hint with the command
to run (only then is pass-cli asked, so normal shell starts stay fast).

Without a pass-cli login the secrets file is rendered empty: the rest of the
dotfiles still apply. Added a field in Proton Pass? `chezmoi apply` again.

Never put files that tools rewrite at runtime under chezmoi (e.g.
`~/.claude/.credentials.json`, `~/.claude.json`, omp's `agent.db`): copies of
live OAuth tokens go stale as soon as the original refreshes.
