# selene-action

Installs the [selene](https://github.com/Kampfkarren/selene) Lua linter in GitHub Actions, at the
version the project pins in `.tool-versions`, and puts it on `PATH`.

```yaml
- uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1  # v7.0.1
  with:
    persist-credentials: false
- uses: chaotic-ground/selene-action@<commit SHA>  # vX.Y.Z
- run: selene src spec
```

> [!NOTE]
> No moving major tag is published here, so pin by commit SHA, as GitHub recommends for
> third-party actions.

It is a composite action: it downloads the release zip from the CDN, with no REST API call and no
token.

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | detected | Version to install (e.g. `0.33.0`). Unset means: read `.tool-versions`. |
| `working-directory` | workspace | Where `.tool-versions` is read. |

## Outputs

| Output | Description |
|---|---|
| `version` | The version installed. |

## Version

With no `version`, the `selene` line of `.tool-versions` in `working-directory` decides, as
asdf reads it. With neither, the action fails rather than guess:

```text
selene 0.33.0
```

Then no workflow carries the version, and a tool such as updatecli or Renovate can bump that one
line.

## Platforms

selene publishes builds for Linux on x86-64, macOS on arm64 and Windows on x86-64, so those are
the runners this action supports: `ubuntu-latest`, `macos-latest` and `windows-latest`.
