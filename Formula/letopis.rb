class Letopis < Formula
  desc "Source-linked project memory for AI coding agents"
  homepage "https://github.com/zdkadiev/letopis"
  license "MIT"

  uses_from_macos "git" => :test

  on_macos do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.0/letopis-0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "79c2375d25aa6737748c304d348bb08d3ebcb5d7d4e53baeca99fc487b8412a5"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.0/letopis-0.3.0-x86_64-apple-darwin.tar.gz"
      sha256 "35b44c44bd74996d0ffe131505d0a63d8bafbd384d59292848e40102300273ed"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.0/letopis-0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ba7ece30b868c2ac1fe6e87f1d61248e6e8248ba05c10e2b2699a33651719597"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.0/letopis-0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4b61d29c4709a5d5e58706a82bbfc11338be449a37a2154de536841f4a7c9c96"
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
    assert_empty checked.fetch("result").fetch("errors")
    assert_equal true, searched["ok"]
    assert_equal ["knowledge.md"], searched.fetch("result").map { |link| link.fetch("element_id") }
    assert_equal "letopis 0.3.0\n", shell_output("#{bin}/letopis --version")
  end
end
