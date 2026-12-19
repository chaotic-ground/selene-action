# selene-action

Runs the [selene](https://github.com/Kampfkarren/selene) Lua linter in GitHub Actions, at the
version the project pins in `.tool-versions`, and reports each diagnostic as an annotation.

```yaml
- uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1  # v7.0.1
  with:
    persist-credentials: false
- uses: chaotic-ground/selene-action@<commit SHA>  # vX.Y.Z
  with:
    args: src spec
```

> [!NOTE]
> No moving major tag is published here, so pin by commit SHA, as GitHub recommends for
> third-party actions.

It is a composite action: a few bash steps that download the release zip from the CDN, with no
REST API call and no token.

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | detected | Version to install (e.g. `0.33.0`), or `latest`. Unset means: read `.tool-versions`. |
| `args` | `.` | Arguments passed to selene, split on whitespace. An empty string only installs selene. |
| `working-directory` | workspace | Where `.tool-versions` is read and selene runs. |
| `annotate` | `true` | Turn diagnostics into annotations. Runs selene with `--display-style=Json2`. |
| `sha256` | — | Expected sha256 of the release zip, verified before install when set. |

## Outputs

| Output | Description |
|---|---|
| `version` | The version installed, with `latest` resolved. |

## Version

With no `version`, the `selene` line of `.tool-versions` in `working-directory` decides, as
[mise](https://mise.jdx.dev/) and asdf read it, and the latest release is the fallback when there is
none:

```text
selene 0.33.0
```

Then no workflow carries the version, and a tool such as updatecli or Renovate can bump that one
line.

## Platforms

selene publishes builds for Linux on x86-64, macOS on arm64 and Windows on x86-64, so those are
the runners this action supports: `ubuntu-latest`, `macos-latest` and `windows-latest`.

## After install

selene stays on `PATH`, so with `args: ""` the action only installs it and later steps call it:

```yaml
- uses: chaotic-ground/selene-action@<commit SHA>  # vX.Y.Z
  with:
    args: ""
- run: selene --display-style=quiet src
```
