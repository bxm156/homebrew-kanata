# Signed kanata tap

A Homebrew tap that ships [kanata](https://github.com/jtroo/kanata) as a signed `Kanata.app` for Apple silicon Macs. A GitHub Actions workflow builds kanata from the fork [bxm156/kanata](https://github.com/bxm156/kanata), which is upstream plus a few patches, wraps it in an app bundle, signs it, and publishes it here; the cask installs it to `/Applications`.

## Why

kanata needs Input Monitoring and Accessibility. Homebrew's own kanata is an ad-hoc signed binary in a versioned directory, so macOS treats every new version as a different program and the permissions have to be granted again after each upgrade.

Here kanata is an app with a fixed bundle identifier (`com.bryanmarty.kanata`), signed by the same signer every time, at a path that does not change (`/Applications/Kanata.app`). macOS should then treat each new version as the same app, so the permissions are granted once.

Status: the workflow and cask are in place. That the permissions survive an upgrade has not been verified yet.

## Install

```sh
brew tap bxm156/kanata
brew install --cask bxm156/kanata/kanata
```

kanata is a command-line program inside the bundle. Run it as:

```sh
/Applications/Kanata.app/Contents/MacOS/kanata -c ~/.config/kanata/kanata.kbd
```

Grant **Kanata** Input Monitoring and Accessibility in System Settings → Privacy & Security.

## New kanata versions

Every build comes from the fork `bxm156/kanata`, never from upstream directly, so each one carries the fork's patches. To ship a new upstream release, bring it into the fork and tag the result there, with one more number after upstream's version:

```sh
# in a clone of bxm156/kanata, with jtroo/kanata as the remote "upstream"
git fetch upstream --no-tags
git checkout -b v1.13.0-patched <upstream's v1.13.0 commit>
git cherry-pick <the patch commits>
git tag v1.13.0.1
git push origin v1.13.0-patched v1.13.0.1
```

Do not push upstream's own tags to the fork: the workflow builds any version tag it finds there.

The workflow runs once a day. It uses `brew livecheck` and the cask's `livecheck` block to compare the fork's newest version tag (tags that are not plain versions, such as pre-releases, are ignored) with the version in the cask and, if the tag is newer, builds, signs and publishes it. Scheduled builds are signed but not notarized.

On your Mac, pick up a new build with `brew update && brew upgrade --cask kanata`, then restart kanata.

To build by hand, for the fork's newest tag or a specific version:

```sh
gh workflow run build-kanata.yml -R bxm156/homebrew-kanata
gh workflow run build-kanata.yml -R bxm156/homebrew-kanata -f version=1.13.0.1
```

To build a branch or commit of the fork that has no tag yet, give it as `ref` together with the version to publish it as:

```sh
gh workflow run build-kanata.yml -R bxm156/homebrew-kanata \
  -f ref=v1.13.0-patched -f version=1.13.0.1
```

GitHub pauses scheduled workflows in a repository with no activity for 60 days; re-enable it from the Actions tab if that happens.

## Signing

The workflow signs with [indygreg/apple-code-sign-action](https://github.com/marketplace/actions/apple-code-signing) and, by default, notarizes and staples the app so Gatekeeper accepts it. It reads these repository secrets:

| Secret | What it is |
| --- | --- |
| `SIGNING_P12_BASE64` | Developer ID Application certificate with its private key, exported as `.p12` and base64-encoded |
| `SIGNING_P12_PASSWORD` | Password of that `.p12` |
| `ASC_KEY_ID` | App Store Connect API key ID |
| `ASC_ISSUER_ID` | App Store Connect API issuer ID |
| `ASC_PRIVATE_KEY` | Contents of the `AuthKey_<id>.p8` file for that key |

The three `ASC_*` secrets are only needed for notarization. Run the workflow with `notarize=false` to sign without it.

To check an installed copy: `codesign -dvv /Applications/Kanata.app`.

kanata is licensed LGPL-3.0-only; each release's notes link to the fork tag or branch it was built from, and the licence is included in the bundle.