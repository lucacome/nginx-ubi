# UBI Based Docker Image for NGINX

<p align="left">
<a href="https://scorecard.dev/viewer/?uri=github.com/lucacome/nginx-ubi"><img alt="OpenSSFScorecard" src="https://api.securityscorecards.dev/projects/github.com/lucacome/nginx-ubi/badge"></a>
<a href="https://hub.docker.com/r/nginxcontrib/nginx-ubi"><img alt="Docker Pulls" src="https://img.shields.io/docker/pulls/nginxcontrib/nginx-ubi?style=flat-square"></a>
<a href="https://hub.docker.com/r/nginxcontrib/nginx-ubi/tags?page=1&ordering=last_updated"><img alt="Docker Image Size (tag)" src="https://img.shields.io/docker/image-size/nginxcontrib/nginx-ubi/latest?style=flat-square">
<img alt="Docker Image Version (latest semver)" src="https://img.shields.io/docker/v/nginxcontrib/nginx-ubi?sort=semver&style=flat-square&label=docker%20tag"></a>
<a href="https://github.com/lucacome/nginx-ubi/actions/workflows/docker.yml"><img alt="GitHub Workflow Status" src="https://img.shields.io/github/actions/workflow/status/lucacome/nginx-ubi/docker.yml?logo=github&style=flat-square"></a>
<a href="https://github.com/lucacome/nginx-ubi"><img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/lucacome/nginx-ubi?label=github%20stars&logo=github&style=flat-square"></a>
<img alt="GitHub" src="https://img.shields.io/github/license/lucacome/nginx-ubi?style=flat-square">
</p>

This repository contains the Dockerfiles for building a Red Hat Universal Base image with NGINX, for multiple architectures.

Base image: `redhat/ubi10-minimal` (final stage), with `redhat/ubi10` as the build stage for source builds.

NGINX modules installed: `nginx-module-xslt`, `nginx-module-image-filter` and `nginx-module-njs`.

## Supported Architectures

Currently supported linux architectures: `amd64`, `arm64`, `ppc64le`, `s390x`.

| Architecture       | Dockerfile            | NGINX source                     |
| ------------------ | --------------------- | -------------------------------- |
| `amd64`, `arm64`   | `Dockerfile.prebuilt` | Official nginx.org RPMs          |
| `ppc64le`, `s390x` | `Dockerfile`          | Built from nginx.org source RPMs |

All architectures are published together as a single multi-arch image manifest.

## Images and Tags

The image is published to:

- Docker Hub: `nginxcontrib/nginx-ubi`
- GitHub Container Registry: `ghcr.io/lucacome/nginx-ubi`
- Aliases on Docker Hub: `nginxcontrib/nginx:latest-ubi` and `nginxcontrib/nginx:<nginx-version>-ubi`
- Aliases on GHCR: `ghcr.io/lucacome/nginx:latest-ubi` and `ghcr.io/lucacome/nginx:<nginx-version>-ubi`

Tags:

- `<nginx-version>` — e.g. `1.31.11`
- `latest` — latest build

There are no separate project releases: image tags follow the NGINX version
they contain. Renovate opens pull requests to update the pinned NGINX and UBI
base image versions, and a daily scheduled workflow rebuilds the images when
the base image is updated, so images track the latest supported versions once
update PRs are merged.

## Security

Report vulnerabilities privately using
[GitHub security advisories](https://github.com/lucacome/nginx-ubi/security/advisories/new).
See [SECURITY.md](https://github.com/lucacome/nginx-ubi/blob/main/SECURITY.md)
for the security policy.
