class Letopis < Formula
  desc "Source-linked project memory for AI coding agents"
  homepage "https://github.com/zdkadiev/letopis"
  license "MIT"

  uses_from_macos "git" => :test

  on_macos do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.1/letopis-0.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "d88df9674bdb522becc02b5867f8ed4a3efa5c4533b607ffd3e93fa898168995"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.1/letopis-0.5.1-x86_64-apple-darwin.tar.gz"
      sha256 "779e28c15ef896f585aaf9b35ec47eb1f99a6f0b8b6964dfc2fee4f6684e71e8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.1/letopis-0.5.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "202e94ba37df8fde3ab601d074760f4b2306779c2e19152ee83e1e28ed2eb5a2"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.1/letopis-0.5.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fbdd1da7a2c394ff8f0b97dc7bf43cdff48cc79efb81cc43a6b856a6fb1a45e1"
    end
  end

  def install
    bin.install "letopis"
    pkgshare.install "LICENSE", "THIRD_PARTY_NOTICES.txt", "BUILD.json"
  end

  test do
    # Given: a temporary Git worktree with one marked concept.
    system "git", "init", "--quiet"
    (testpath/"knowledge.md").write <<~MARKDOWN
      <!-- letopis: {"created_at":1793491200} -->
      # Retry budget
      Keep retries bounded.
    MARKDOWN
    # When: the installed executable initializes, validates and searches knowledge.
    initialized = JSON.parse(pipe_output("#{bin}/letopis init", "{}\n", 0))
    checked = JSON.parse(pipe_output("#{bin}/letopis check", "{}\n", 0))
    searched = JSON.parse(pipe_output("#{bin}/letopis search", '{"query":"retry","limit":10}', 0))
    # Then: it reports success and finds the authored concept.
    assert_equal true, initialized["ok"]
    assert_equal true, checked["ok"]
    assert_empty checked.fetch("result").fetch("problems")
    assert_equal true, searched["ok"]
    assert_equal ["knowledge.md"], searched.fetch("result").map { |link| link.fetch("element_id") }
    assert_equal "letopis 0.5.1\n", shell_output("#{bin}/letopis --version")
  end
end
