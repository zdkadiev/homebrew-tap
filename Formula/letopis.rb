class Letopis < Formula
  desc "Source-linked project memory for AI coding agents"
  homepage "https://github.com/zdkadiev/letopis"
  license "MIT"

  uses_from_macos "git" => :test

  on_macos do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.1/letopis-0.3.1-aarch64-apple-darwin.tar.gz"
      sha256 "0bef1f1a47696657343e7c4c9c159e02e03d8ea381c98818879e3fe064750ec0"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.1/letopis-0.3.1-x86_64-apple-darwin.tar.gz"
      sha256 "afa98b329a40f3690296a6629e016e98a12001bbfe232c21b21fc8c06817d432"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.1/letopis-0.3.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2ecaa9fe8def40b5903b032400b7911b60b3ea27a401d42d7b44069bde400a2e"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.3.1/letopis-0.3.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1d57191bd1546714d1be45ea2582625ea26638f78e0d541b5ee58b0bad7450ba"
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
    assert_equal "letopis 0.3.1\n", shell_output("#{bin}/letopis --version")
  end
end
