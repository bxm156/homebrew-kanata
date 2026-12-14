cask "kanata" do
  # version and sha256 are updated by .github/workflows/build-kanata.yml.
  version "1.12.0.1"
  sha256 "ba74713a85630555abde0bcdcd669053e1213108e91c614d8a57b11dddd5db9e"

  url "https://github.com/bxm156/homebrew-kanata/releases/download/kanata-v#{version}/Kanata-#{version}.zip"
  name "Kanata"
  desc "Keyboard remapper, built from upstream source and signed"
  homepage "https://github.com/jtroo/kanata"

  # Tells `brew livecheck` where new versions come from: upstream's latest
  # release (pre-releases are skipped), not this tap's own releases. The build
  # workflow uses it to decide when to build.
  livecheck do
    url "https://github.com/jtroo/kanata"
    strategy :github_latest
  end

  depends_on arch: :arm64

  # Installed to /Applications/Kanata.app: a fixed path, removed on uninstall.
  app "Kanata.app"

  caveats <<~EOS
    kanata is a command-line program inside the app bundle. Run it as:
      #{appdir}/Kanata.app/Contents/MacOS/kanata

    Grant Kanata Input Monitoring and Accessibility once, in
    System Settings -> Privacy & Security.
  EOS
end
