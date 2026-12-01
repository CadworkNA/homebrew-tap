# Cadwork Homebrew tap

Casks for [Homebrew](https://brew.sh) on macOS.

| Cask | What it is |
| --- | --- |
| `cctrack` | [cctrack](https://github.com/CadworkNA/cctrack) shows how much of your Claude Code subscription usage you have used, and where it is heading. |

```sh
brew tap cadworkna/tap
brew install --cask cadworkna/tap/cctrack
```

`brew upgrade --cask cctrack` updates it.

The `Bump` workflow sets the version and the hash in `Casks/cctrack.rb` within the hour after a cctrack release, once
the new cask has passed the checks of `scripts/check-cask.sh`. GitHub disables its schedule after 60 days without a
commit here: enable the workflow again then, or run it by hand after a release.
