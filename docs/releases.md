# Builds and releases

The [Game server images workflow](https://github.com/opentreecz/game-server/actions/workflows/images.yml)
publishes one package per game. Each [GitHub Release](https://github.com/opentreecz/game-server/releases)
lists the seven pull commands, image digests and the installed Xonotic version.

## Choose an image

- `ghcr.io/opentreecz/game-server/xonotic:latest` tracks the latest promoted build.
- `ghcr.io/opentreecz/game-server/xonotic:v1.0.1` selects a particular release.
  Use a tag from the releases page and substitute the desired game directory name.
- To pin the exact bytes, use `ghcr.io/opentreecz/game-server/xonotic@sha256:…`
  with the full digest shown for that game. The `build-<run-id>` tags are
  intermediate candidates.

```sh
docker pull ghcr.io/opentreecz/game-server/xonotic:latest
docker image inspect ghcr.io/opentreecz/game-server/xonotic:latest \
  --format '{{json .Config.Labels}}'
docker run --rm --entrypoint cat ghcr.io/opentreecz/game-server/xonotic:latest /opt/xonotic/VERSION
```

The OCI labels identify the Git release, revision and source repository.
`org.xonotic.version` identifies the upstream game in published Xonotic images.
Running containers keep their current images until [recreated](configuration.md#apply-an-image-update).

## When a release happens

| Trigger | Result |
|---|---|
| Pull request | Validate Compose and shell scripts, build all seven images and check their UDP ports. |
| Push to `main` | Build, test and publish all seven games together. |
| Daily at 03:17 UTC | Rebuild with fresh base images and downloads, even when the Git commit has not changed. |
| Actions → Game server images → Run workflow on `main` | Start the same release process manually. |

1. The workflow finds the highest numeric `vMAJOR.MINOR.PATCH` Git tag and
   increments its patch number. The existing `v1.0.0` is the baseline.
   The workflow also resolves the [stable Xonotic version](xonotic.md#check-or-pin-the-game-version).
2. The matrix builds each independent directory for `linux/amd64` with
   `--pull --no-cache`, starts the server and checks every advertised UDP
   port. For Xonotic it also verifies the installed version.
3. Each successful `main` job stages its image on GHCR under the workflow
   run ID. A failed matrix job blocks promotion and release creation.
4. The release job checks that `main` still points at the tested commit,
   resolves all seven image digests, then publishes `:vX.Y.Z` and `:latest`.
   GitHub creates the release and its tag at that commit. There is no
   version-bump commit or second tag-triggered workflow.

Only Xonotic follows the official stable download automatically. AssaultCube
and Warsow use checksum-pinned archives. The other images use Debian packages
or source. [Dependabot](https://github.com/opentreecz/game-server/blob/main/.github/dependabot.yml)
checks GitHub Actions, all seven Docker contexts and the documentation's
Python dependencies weekly.

## First-time setup

1. Enable GitHub Actions. Allow the repository's workflow token to publish
   packages and create releases. The workflow requests `packages: write`
   for publication and `contents: write` for the release job. It uses
   `GITHUB_TOKEN` automatically. If a package already exists, grant this
   repository Actions access in that package's settings.
2. After the first push, check each game under [organization packages](https://github.com/orgs/opentreecz/packages).
   New GHCR packages can be private even for a public repository. To allow
   anonymous pulls, open **Package settings → Change visibility → Public**
   for each. For private images, authenticate to `ghcr.io` with a GitHub
   account that can read the package and a classic token with `read:packages`.
3. In [Settings → Pages](https://github.com/opentreecz/game-server/settings/pages)
   choose **GitHub Actions** as the source. Run
   [Documentation](https://github.com/opentreecz/game-server/actions/workflows/pages.yml)
   on `main` if the initial build ran before Pages was enabled. Future
   documentation changes deploy to [GitHub Pages](https://opentreecz.github.io/game-server/).

## Preview the documentation

From the repository root with Python 3.13:

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/mkdocs build --strict
.venv/bin/mkdocs serve
```

Open the address printed by MkDocs. The Pages workflow builds the same
Markdown in strict mode on documentation pull requests and on `main`.
