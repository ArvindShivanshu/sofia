# Homebrew cask template, filled at release: the Release workflow sets `version`
# and `sha256` (the SHA-256 of Sofia-macOS.dmg as listed in SHA256SUMS) and
# attaches the filled sofia.rb to the release. The zero placeholder below
# never matches a real download, so an unfilled cask fails closed.
cask "sofia" do
  version "0.0.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/simplora-ai/sofia/releases/download/v#{version}/Sofia-macOS.dmg",
      verified: "github.com/simplora-ai/sofia/"
  name "Sofia"
  desc "Open-source voice and screen agent that clicks and types in your apps"
  homepage "https://simplora.in/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"

  app "Sofia.app"

  zap trash: [
    "~/.config/sofia",
    "~/.sofia",
    "~/Library/Application Support/Sofia",
    "~/Library/Logs/Sofia",
    "~/Library/Preferences/ai.sofia.app.plist",
  ]

  caveats <<~EOS
    Sofia is not notarized yet. The first time you open it, macOS blocks it:
    open System Settings > Privacy & Security and click Open Anyway.
  EOS
end
