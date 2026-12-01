cask "cctrack" do
  version "0.7.0"
  sha256 "1b2737b36f7f601f0ac4476a6b1306056f5c9ee147ac37ab0c3fae84808154fd"

  url "https://github.com/CadworkNA/cctrack/releases/download/v#{version}/cctrack-#{version}-macos.zip"
  name "cctrack"
  desc "Shows Claude Code subscription usage and where it is heading"
  homepage "https://github.com/CadworkNA/cctrack"

  livecheck do
    url :url
    strategy :github_latest
  end

  # cctrack.app itself asks for 13.3.
  depends_on macos: :ventura

  app "cctrack.app"
  binary "#{appdir}/cctrack.app/Contents/MacOS/cctrack-line"

  uninstall quit: "ca.cadwork.cctrack"

  zap trash: [
    "~/Library/Application Support/cctrack",
    "~/Library/Preferences/ca.cadwork.cctrack.plist",
    "~/Library/Saved Application State/ca.cadwork.cctrack.savedState",
  ]

  caveats <<~EOS
    Start cctrack: its window offers to make cctrack-line the status line command of Claude Code.
    Before uninstalling, run `cctrack-line --uninstall` to put the previous status line back.
  EOS
end
