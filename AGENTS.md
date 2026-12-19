# Repository guide

This repository builds UBI-based NGINX container images for `amd64`,
`arm64`, `ppc64le`, and `s390x`. It contains no application code: just
Dockerfiles, CI workflows, and lint/tooling config.

## Layout

- `Dockerfile` — builds NGINX from source RPMs on `redhat/ubi10`, then
  packages the result on `redhat/ubi10-minimal`; used for `linux/ppc64le`
  and `linux/s390x`.
- `Dockerfile.prebuilt` — installs official nginx.org RPMs on
  `redhat/ubi10-minimal`; used for `linux/amd64` and `linux/arm64`.
- `.github/workflows/docker.yml` — builds both images, then combines their
  digests into one multi-arch manifest pushed to `nginxcontrib/nginx-ubi`
  (Docker Hub) and `ghcr.io/lucacome/nginx-ubi`, plus `nginxcontrib/nginx:*`
  aliases. Also scans the SBOM.
- `.github/workflows/update-docker-images.yml` — daily check whether the UBI
  base image changed since the published image was built; triggers
  `docker.yml` via `repository_dispatch`.
- `.github/workflows/lint.yml` — runs `mise run lint` and arbitre.
- `.github/workflows/dockerhub-description.yml` — syncs `README.md` to the
  Docker Hub repo description.
- `renovate.json` — Renovate config (extends `github>lucacome/common`);
  disables UBI patch updates. Renovate manages tool and action bumps.
- `hk.pkl` — hk lint/format/pre-commit hook definitions.
- Linter configs: `.editorconfig`, `.markdownlint-cli2.yaml`, `.ryl.toml`,
  `.typos.toml`, `.github/arbitre.yaml`.

## Tooling and checks

This project uses mise for its tools, environment variables and tasks. Run
`mise status` before adding a version manager, an `.envrc`, or a Makefile
target.

- Tools are pinned in `.mise.toml`. Add or bump them with
  `mise use <tool>@<version>` (writes `.mise.toml` and installs it); Renovate
  also bumps them. Do not install project tools globally. Use
  `mise install` to install pinned tools, `mise ls --current` to check for
  `(missing)` ones, and `mise status` to diagnose config/trust issues.
- Prefer `mise run <task>` or `mise exec -- <cmd>` over bare tool commands so
  the project's pinned versions and env are used.
- `mise run lint` (alias `l`) — `hk check --all`.
- `mise run format` (alias `fmt`) — `hk fix --all`.
- `mise run postlint` — `git diff --exit-code`; fails if format/fix left
  changes, so run `mise run format` and commit the result.
- `hk.pkl` runs these linters: `dockerfile-roast`, `editorconfig-checker`,
  `mise`, `pkl-lint`, `ryl`, `ryl_format`, `ryl_markdown`,
  `ryl_markdown_format`, `markdownlint`, `codespell`, `typos`, plus generic
  whitespace/line-ending/JSON/symlink checks. The pre-commit hook also runs
  `betterleaks`, large-file, merge-conflict, private-key, and
  no-commit-to-branch checks.
- `.agents/skills` contains mise-managed skill links and `.claude/skills` is
  a symlink to that directory (`[settings.skills]`); don't edit them by hand.

There are no unit tests. Verify changes with `mise run lint`; CI's lint
workflow runs the same check and also runs `arbitre` in a separate job.
After editing tasks in `.mise.toml`, check them with `mise tasks validate`
and `mise run --dry-run <task>`.

## Conventions

- EditorConfig: UTF-8, LF, final newline, trimmed trailing whitespace, 4-space
  indent; 2-space indent for `md`, `yml`, `yaml`, `pkl`, `json`.
- YAML (workflows, etc.) is linted and formatted by `ryl`: max line length
  120, double quotes, `key-ordering` disabled. Intentionally empty YAML
  values (like bare `workflow_dispatch:`) need an inline
  `# ryl disable-line rule:empty-values` comment, matching existing files.
- Markdown is linted by `markdownlint-cli2` with `.markdownlint-cli2.yaml`;
  `.github/` is ignored.
- Always keep documentation up to date when making changes: update
  `README.md` (and any other affected docs/AGENTS.md) in the same change for
  architecture/build changes, modules, image names/tags, workflows, or
  tooling. Avoid hardcoding fast-moving NGINX/UBI versions in docs where
  possible. `README.md` is published to Docker Hub as the image description,
  so outdated docs ship directly to users.
- `codespell` and `typos` run on all files; `arbitre` is whitelisted in
  `.typos.toml` (French word and tool name) — don't remove that entry.
- Workflows: pin third-party actions to exact versions, set
  `persist-credentials: false` on checkout, use least-privilege
  `permissions`, and set `timeout-minutes` on every job (arbitre enforces a
  10-minute default). `.github/arbitre.yaml` intentionally ignores certain
  rules for workflow files; don't drop those ignores without checking the
  rule first.
- Secrets (`DOCKER_USERNAME`, `DOCKER_PASSWORD`, `REPO_ACCESS_TOKEN`) are
  GitHub Actions secrets; never commit secrets or `.env` values.

## Image versions and build args

- The NGINX version comes from the `FROM nginx:<version>` line in
  `Dockerfile`; CI greps that line and pulls `nginx:<version>` to read its
  `NJS_VERSION` env var.
- Base image is `redhat/ubi10-minimal:<version>` in the final stage (and
  `redhat/ubi10:<version>` for the build stage in `Dockerfile`).
- Both Dockerfiles accept `NGINX` and `NJS` build args; CI passes the
  values derived above. Keep the `FROM` version references consistent across
  both Dockerfiles and let Renovate/the scheduled workflow drive bumps rather
  than editing them ad hoc.
