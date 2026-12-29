# Homelab

Docker Compose stacks for a homelab, deployed from GitLab CI. German and English documentation is built from `src/docs` and published with GitLab Pages.

## Layout

| Path                        | Purpose                                                       |
| --------------------------- | ------------------------------------------------------------- |
| `src/docker`                | One Compose file per service.                                 |
| `src/.config`               | Configuration rendered onto the host.                         |
| `src/cli`                   | Secrets, generation, SSH, and Compose deploy.                 |
| `src/docs`                  | Documentation site. Markdown lives in `src/docs/src/content`. |
| `.gitlab/homelab.yml`       | Deploy pipeline.                                              |
| `.gitlab/documentation.yml` | Pages pipeline.                                               |

## Documentation

```bash
cd src/docs
npm ci
npm run build
```

`npm run build` compiles TypeScript and the Markdown into `src/docs/public`. German is the default language. The site stores the language and the light or dark theme in the browser.

## Deploy

A push to the default branch deploys changed Compose files and, when `src/docs` changes, the documentation. Secrets stay in Bitwarden Secrets Manager and are not part of this repository.

## Local Make commands

Run `make` or `make help` at the repository root to list the available commands. `make check` validates shell and Zsh syntax.

### Zsh

`make zsh` (or `make zsh-install`) updates only `~/.zshrc` from `src/.config/zsh` and inserts the absolute path of the current checkout as `SETUP_ROOT`. Run it again after moving the repository. Restart Zsh after syncing. `make zsh-oh-my-zsh` optionally installs Oh My Zsh after confirmation.

### CLI and deployment

| Command | Purpose |
| --- | --- |
| `make bitwarden` / `make bitwarden-get SECRET_KEY=EMAIL` | Fetch secrets or read one generated value. |
| `make generate` | Render and deploy generated configuration. |
| `make ssh` | Connect and show the remote deployment directory. |
| `make ssh-run COMMAND="docker ps"` | Run a command through `src/cli/ssh.sh ssh_run`. |
| `make compose-list` / `make compose-upload` | List selected stacks or upload without deploying; uploads and remote Compose commands are dispatched through `src/cli/ssh.sh`. |
| `make compose COMPOSE_STACKS="traefik dashy"` | Deploy selected stack(s) over SSH; without the variable it deploys changed stacks. |
| `make docker DOCKER_STACK=dashboard DOCKER_ARGS="up -d"` | Run a Docker Compose command locally on this Mac; the env file is `data/generated/bw`. |
| `make ssh-docker DOCKER_STACK=dashboard DOCKER_ARGS="up -d"` | Upload Compose/config files and run a Docker Compose command on the iMac over SSH. |
| `make install` | Install `sshpass`, Docker CLI, Docker Compose, Colima, and Tailscale; start both services and apply macOS server power settings. |
| `make macos` | Apply Mac Mini server energy settings: no sleep, no system sleep, automatic restart, and 5-minute display sleep. |
| `make deploy` | Run the full CLI deployment sequence. |
| `make ssh-key-setup` | Create/show the local key **and reset `~/.ssh/known_hosts`**. |
| `make pull` | Run `pull.sh`; when the worktree is clean it can commit and push changes. |

### Settings and security

- `make settings-brew BREW_ARGS="--list"` lists Homebrew packages. Use `BREW_ARGS=all`, `formulae`, or `casks` to install; selected formulae/casks can be supplied after those modes, for example `make settings-brew BREW_ARGS="formulae git gh"`.
- `make settings-git` configures the global Git identity using the generated Bitwarden secrets.
- `make settings-tailscale ACTION=status` checks the Tailscale service. `ACTION=start` starts Tailscale persistently; without `ACTION`, forwarding and advertised routes are configured.
- `make settings-pull-schedule` reports the LaunchAgent status. Set `ACTION=install`, `remove`, or `run` to manage or run it.
- `make settings-colima` reports the Colima LaunchAgent status. Set `ACTION=install`, `remove`, or `run` to manage it; `make install` configures and starts it.
- `make security` runs all security checks. Set `SECURITY_COMMAND=host`, `host-harden`, `github`, `virus`, or `gitleaks` to run one check. For virus and gitleaks scans, `IMAC_REPO_DIR` from Bitwarden sets the repository scan path; you can override it with `IMAC_REPO_DIR=/path/to/scan`. `host-harden` changes macOS firewall settings after confirmation.

Commands that install packages, modify system settings, reset SSH host keys, deploy services, or commit/push changes can have lasting effects. Review their output and prompts before confirming.
