---
name: github-workflows
description: Design, write, name, and review GitHub Actions workflows and jobs in a clear, plain-English, build-once-deploy-anywhere style. Use whenever the user asks to create, add, fix, rename, or review `.github/workflows/*.yml`, CI/CD pipelines, build or release workflows, deploy workflows, or GitHub Actions jobs — even if they only say "add CI", "set up workflows", "add a release workflow", "set up auto-deploy", or "clean up the jobs".
---

# GitHub Workflows

Write GitHub Actions workflows that read like plain English in the Actions tab, reuse checks cleanly, and separate building an immutable version from deploying it.

## 1. Naming rules

Every workflow, job, and step should explain itself to a human skimming the GitHub Actions UI.

| Element | Rule | Good | Avoid |
| --- | --- | --- | --- |
| Workflow file | Short kebab-case verb-noun | `check-code.yml`, `build.yml`, `deploy.yml` | `main.yml`, `pipeline.yml`, `ci-cd.yml` |
| Workflow `name:` | Plain-English imperative phrase | `Check the code`, `Build a version`, `Deploy a version` | `CI`, `CD`, `Docker Build` |
| `run-name:` | Include version / target when relevant | `Build ${{ github.ref_name }}`, `Deploy ${{ inputs.version }}` | Leaving generic run titles |
| Job key (`id`) | One short lowercase word for clean `needs:` | `check`, `tag`, `ci`, `build`, `deploy` | `run_all_unit_tests_job` |
| Job `name:` | Plain-English phrase describing the job | `Run the checks`, `Check the version tag`, `Build and publish the image` | `web`, `test`, `job1`, `verify` |
| Step `name:` | Short imperative sentence | `Check out the code`, `Lint the code`, `Refuse to rebuild an existing version` | `Checkout`, `Run npm test`, unnamed multi-line `run:` blocks |

Put a short comment block right under `name:` explaining the workflow's contract: how versions are chosen, where artifacts/images go, and what happens next.

## 2. Standard 3-workflow architecture

Split responsibilities across up to three focused workflows rather than one giant pipeline:

| Workflow file | Display name | Triggers | Jobs (in order) |
| --- | --- | --- | --- |
| `check-code.yml` | `Check the code` | `pull_request`, `push` (`main`), `workflow_call`, `workflow_dispatch` | `check` (`Run the checks`) |
| `build.yml` | `Build a version` | `push: tags: ['v*']` (automatic) or `workflow_dispatch` (manual) | `tag` (`Check the version tag`) → `ci` (`Check the code`, calls `check-code.yml`) → `build` (`Build and publish the image` or `Build the release`) |
| `deploy.yml` | `Deploy a version` | `workflow_dispatch` (`version`, plus `environment` if staging + production exist) | `deploy` (`Run the version in the environment`) |

### Why this split matters

- **Reuse checks without duplication:** `check-code.yml` exposes `workflow_call`, so `build.yml` invokes `uses: ./.github/workflows/check-code.yml` on the exact tagged commit.
- **Build once, promote anywhere:** `build.yml` produces an immutable artifact or container image (`<image>:<version>` and `<image>:sha-<commit>`) and **refuses to overwrite an existing version**.
- **Deploy never rebuilds:** `deploy.yml` checks that `<image>:<version>` exists, repoints the environment tag (`:prod` / `:staging`) via `docker buildx imagetools create`, and prints a `$GITHUB_STEP_SUMMARY` with the next action. Rolling back is the same run with an older version.

For apps without containers (e.g., desktop binaries or mobile APKs), keep the same `tag` → `ci` → `build` shape and upload the built artifact to the GitHub release instead of a container registry.

## 3. Safety & hygiene checklist

Check every workflow against these guardrails before finishing:

1. **Pinned runner & timeout:** Use `runs-on: ubuntu-24.04` (avoid drifting `ubuntu-latest` where possible) and set `timeout-minutes` on every job.
2. **Least-privilege permissions:** Set `permissions: contents: read` at the workflow top level. Grant `contents: write` or `packages: write` only on the specific job that publishes.
3. **Smart concurrency:**
   - On `check-code.yml`: cancel superseded PR runs with `cancel-in-progress: ${{ github.event_name == 'pull_request' }}`.
   - On `build.yml` and `deploy.yml`: set `cancel-in-progress: false` so an in-flight publish or deploy is never cut in half.
4. **Version & branch guardrails (in `tag` job):**
   - Validate semver (`^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$`).
   - Require non-prerelease tags to be ancestors of `origin/main` (`git merge-base --is-ancestor`).
   - Fail with actionable `::error::` messages that tell the operator exactly how to fix it.
5. **Immutable versions:** Before pushing a container image, inspect `<image>:<version>` and fail if it already exists (`A version is built once and never replaced: tag a new version.`).
6. **Helpful summary:** On deploy or release jobs, write a short Markdown block to `$GITHUB_STEP_SUMMARY` stating the published version, tag/image, and any manual follow-up (such as pressing Redeploy in Dokploy or verifying a health endpoint).

## 4. Skeletons

### `check-code.yml`
```yaml
name: Check the code

on:
  pull_request:
  push:
    branches: [main]
  workflow_call:
  workflow_dispatch:

concurrency:
  group: ci-${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

permissions:
  contents: read

jobs:
  check:
    name: Run the checks
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    steps:
      - name: Check out the code
        uses: actions/checkout@v4
      # Set up toolchain, install with lockfile, lint, test, build
```

### `build.yml` (automatic on `v*` tags)
```yaml
name: Build a version

# Runs automatically when a version tag (for example v1.0.0) is pushed or created
# with a GitHub release. Checks the tag and code, builds and pushes one immutable
# image to GHCR, and creates the GitHub release if it does not exist yet.

run-name: Build ${{ github.ref_name }}

on:
  push:
    tags: ['v*']

concurrency:
  group: build-${{ github.ref_name }}
  cancel-in-progress: false

permissions:
  contents: read

jobs:
  tag:
    name: Check the version tag
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    outputs:
      version: ${{ steps.version.outputs.version }}
      prerelease: ${{ steps.version.outputs.prerelease }}
      sha: ${{ steps.commit.outputs.sha }}
    steps:
      # Validate tag format, check out tag, require non-prerelease tag on main

  ci:
    name: Check the code
    needs: tag
    uses: ./.github/workflows/check-code.yml

  build:
    name: Build and publish the image
    needs: [tag, ci]
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    permissions:
      contents: write
      packages: write
    steps:
      # Sign in to GHCR, refuse rebuild if tag exists, build & push :version + :sha-..., ensure release exists
```

### `deploy.yml` (production)
```yaml
name: Deploy a version

# Points production at one already-built version (see "Build a version").
# Never builds. Rolling back is the same run with an older version.

run-name: Deploy ${{ inputs.version }} to production

on:
  workflow_dispatch:
    inputs:
      version:
        description: The version to run, without the v (for example 1.0.0)
        type: string
        required: true

concurrency:
  group: deploy-production
  cancel-in-progress: false

permissions:
  contents: read
  packages: write

jobs:
  deploy:
    name: Run the version in production
    runs-on: ubuntu-24.04
    timeout-minutes: 10
    environment: production
    steps:
      # Validate version, sign in to GHCR, verify image exists, point :prod -> :version, write summary
```

## 5. Before finishing

1. Verify every workflow has plain-English `name:`, `run-name:` (where parameterized), job `name:`, and step `name:`.
2. Confirm no secrets, tokens, or real URLs are hardcoded — use `secrets.*`, `vars.*`, or `github.repository`.
3. Confirm YAML syntax parses cleanly (e.g., with `python3 -c "import yaml, glob; ..."` or `actionlint` if installed).
