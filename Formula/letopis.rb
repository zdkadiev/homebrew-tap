class Letopis < Formula
  desc "Source-linked project memory for AI coding agents"
  homepage "https://github.com/zdkadiev/letopis"
  license "MIT"

  uses_from_macos "git" => :test

  on_macos do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.6.0/letopis-0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "0ab8027ce741e2b8b3c30df33501581be49818f03a99dd0ee60de15e4bac9a76"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.6.0/letopis-0.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "8d62414e8b8fa9e7232dd1f3f1d687d3c8049f2ef313241567fa6865077e0ca9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.6.0/letopis-0.6.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "fa381ce6ac5e3ee849309ebdfa989ae2829326afd948d2f35d85e2335ca017e3"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.6.0/letopis-0.6.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "60311329f565ac4a4f28f06e3998fec5c53ea19b6c30d93c3494fa3f9d3f66aa"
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
    assert_equal "letopis 0.6.0\n", shell_output("#{bin}/letopis --version")
  end
end
