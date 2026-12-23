cask "kanata" do
  # version and sha256 are updated by .github/workflows/build-kanata.yml.
  version "1.13.0.1"
  sha256 "a2079fbccc5a3c642ad49f2a494d7e5bc8332c6602ab3965e22bd74c5438e9aa"

  url "https://github.com/bxm156/homebrew-kanata/releases/download/kanata-v#{version}/Kanata-#{version}.zip"
  name "Kanata"
  desc "Keyboard remapper, built from the bxm156/kanata fork and signed"
  homepage "https://github.com/jtroo/kanata"

  # Tells `brew livecheck` where new versions come from: version tags of the
  # fork that every build comes from (v1.13.0.1; anything else, such as a
  # pre-release tag, is skipped), not upstream or this tap's own releases.
  # The build workflow uses it to decide when to build.
  livecheck do
    url "https://github.com/bxm156/kanata.git"
    strategy :git
    regex(/^v?(\d+(?:\.\d+)+)$/i)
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
