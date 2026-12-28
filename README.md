<h1 align="center">Gigly - Community Health Files</h1>

This repository contains the default [community health files][health-files] for the
[`Gigly`](https://github.com/gigly-inc) organization.

[health-files]: https://help.github.com/en/github/building-a-strong-community/creating-a-default-community-health-file

## Renovate presets

`default.json` is the organization's Renovate preset. It extends the shared coding standards, which update only
themselves and GitHub Actions. It keeps this organization's reusable workflows on their version tags, bumps the
`gigly` qlty source's tag in `.qlty/qlty.toml` in the same GitHub Actions PR, and disables its `@gigly-inc` npm
packages, since Renovate cannot read their registry. It raises the new digests of Dockerfile base images under their
current tags as one "Base images" PR, reading each `${BASE_REGISTRY}` from the Dockerfile's own `ARG` default; a new
tag stays a manual change. A repository uses it with:

```json
{
    "$schema": "https://docs.renovatebot.com/renovate-schema.json",
    "extends": ["github>gigly-inc/.github"]
}
```

`application.json` is for applications, which ship their lock files. It extends `default.json` and enables composer and
npm updates: minor and patch updates come as one PR early on Monday (UTC), each major has its own PR, nothing is
automerged except the coding standards, and lock files are maintained weekly. An application extends
`github>gigly-inc/.github:application` in place of the default.

## Required workflows

The organization's "Validate Master (Trunk)" ruleset runs two workflows from this repository on every pull request to
every repository's default branch:

- `pr-title-lint.yml` checks the title against Conventional Commits.
- `dependency-review.yml` fails a pull request that adds a dependency with a known vulnerability, moves one to a
  vulnerable version, or adds one under a license its `allow-licenses` does not list. To accept another license, or one
  package, change the workflow here.

## OS upgrades action

`.github/actions/os-upgrades` decides whether a scheduled or dispatched release rebuilds master's head. It returns
`rebuild` and the `tag` to build: `<sha>-<run_id>` when the head's newest image has OS packages to upgrade, `<sha>` when
the head has no image, and `rebuild=false` with no tag when nothing is upgradable. A push builds as before, without
it.

On Debian it counts only what `apt-get upgrade --with-new-pkgs --no-install-recommends` would install, so the
image's Dockerfile must upgrade with the same options. The log lists the packages apt would keep back.

A release job calls it after assuming its push role and logging Docker in to the registry:

```yaml
on:
    push:
        branches: [ master ]
    schedule:
        - cron: '<staggered per repository>'
    workflow_dispatch:
        inputs:
            force:
                description: Rebuild without checking for packages to upgrade
                type: boolean
                default: false

# In the push job:
-   name: Check for OS upgrades
    id: upgrades
    if: github.event_name != 'push'
    uses: gigly-inc/.github/.github/actions/os-upgrades@<version>
    with:
        registry: ${{ env.REGISTRY }}
        repository: <repository>
        force: ${{ github.event_name == 'workflow_dispatch' && inputs.force }}
```

The build steps then run `if: steps.upgrades.outputs.rebuild != 'false'` and tag
`${{ steps.upgrades.outputs.tag || github.sha }}`; a scheduled run always checks.

A forced dispatch is for recovery, such as an image whose scan expired or failed. Recover with a new dispatch, never a
re-run: a re-run keeps the run id, so it reads back the image the run already pushed. Wait for the rebuilt image's scan
to finish before promoting it.

## qlty source

`source.toml` layers this organization's lint policy over the shared coding standards. Its `security/zizmor.yml`
lets this organization's actions and reusable workflows keep their version tags, as GitHub's and the coding standards'
own do. A repository adds it after the coding standards source in `.qlty/qlty.toml`:

```toml
[[source]]
name = "gigly"
repository = "https://github.com/gigly-inc/.github"
tag = "<version>"
```

zizmor cannot extend a config, so the file repeats the coding standards' policy. Keep the two in step when that one
changes.
