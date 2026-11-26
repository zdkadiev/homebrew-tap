class Letopis < Formula
  desc "Source-linked project memory for AI coding agents"
  homepage "https://github.com/zdkadiev/letopis"
  license "MIT"

  uses_from_macos "git" => :test

  on_macos do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.4.0/letopis-0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "469c7b4f394e7304667ab0ab3f60f175e9a3e7bcabe8fabef6dc0aa440378d9d"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.4.0/letopis-0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "daeff14e2bfb5dbc2155e4db91dfd937b7054e58fed13dee44edd43bea6d7141"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.4.0/letopis-0.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e9beef6080f6f4dad488c7a67fa0a87aba00e3d77c8f029a69479437702fb6a8"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.4.0/letopis-0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8b3e6887113049b6292fd712ee11ad8d6b4d5eede0b29ac2aba98ef2d802d2d2"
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
    assert_equal "letopis 0.4.0\n", shell_output("#{bin}/letopis --version")
  end
end
