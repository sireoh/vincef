# Vincef

A 3D portfolio website built with React and Vite. The production site is served
by Nginx in a Docker container.

## Requirements

- Node.js 22.x and npm
- Docker
- PowerShell (for the image publishing script)
- Access to push images to GitHub Container Registry (GHCR)

## Local development

Install dependencies and start the Vite development server:

```powershell
npm install
npm run dev
```

Create a production build with `npm run build`. The generated site is written
to `dist/`. Run `npm run lint` to check the source.

## Build and publish the Docker image

`update_docker.ps1` builds the site (optionally), creates a Docker image, and
pushes versioned and `latest` tags to GHCR. From the repository root, run:

```powershell
.\update_docker.ps1
```

The script asks whether to run `npm run build`. Answer `y` or `yes` to build
first; otherwise it uses the existing `dist/` directory. If `dist/` does not
exist, the script stops and asks you to build first.

By default, the script increments the patch version from `VERSION`, then
publishes both `ghcr.io/sireoh/vincef:<version>` and
`ghcr.io/sireoh/vincef:latest`. The updated version is saved to `VERSION` only
after both image pushes succeed.

Choose a different version bump with `-Bump`:

```powershell
.\update_docker.ps1 -Bump patch  # 1.1.0 -> 1.1.1
.\update_docker.ps1 -Bump minor  # 1.1.0 -> 1.2.0
.\update_docker.ps1 -Bump major  # 1.1.0 -> 2.0.0
.\update_docker.ps1 -Bump none   # keep the version in VERSION
```

The examples assume `VERSION` currently contains `1.1.0`; actual bumps use its
current value. To publish under a different GHCR owner or repository, pass
`-Owner` and/or `-Repo`:

```powershell
.\update_docker.ps1 -Owner my-org -Repo my-site -Bump none
```

Authenticate Docker with GHCR before publishing:

```powershell
docker login ghcr.io
```

## Run with Docker Compose

The Compose service uses `ghcr.io/sireoh/vincef:latest` and maps port `6767`
on the host to port `80` in the container:

```powershell
docker compose up -d
```

Open `http://localhost:6767`. Stop the service with:

```powershell
docker compose down
```