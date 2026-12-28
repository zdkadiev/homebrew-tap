class Letopis < Formula
  desc "Source-linked project memory for AI coding agents"
  homepage "https://github.com/zdkadiev/letopis"
  license "MIT"

  uses_from_macos "git" => :test

  on_macos do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.7.0/letopis-0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "aca0352faed4e65370844b250a8a9a6124953144391513d58b0c1ac445853673"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.7.0/letopis-0.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "092be11eb026ca5e978eedec1ea3b38977f368566c8e4c9a1dfce9310ca083ff"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.7.0/letopis-0.7.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0e9f3a1a1531ce3a3db4aec650513a39776a1aaa7b7d9ccf2c39ac8772909fcc"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.7.0/letopis-0.7.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fc64e83679e94d99ada3e7bcd732f3cd565ee06321d53b74bbc597c4f82725c2"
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
    searched = JSON.parse(pipe_output("#{bin}/letopis search", '{"queries":["retry"],"limit":10}', 0))
    # Then: it reports success and finds the authored concept.
    assert_equal true, initialized["ok"]
    assert_equal true, checked["ok"]
    assert_empty checked.fetch("result").fetch("problems")
    assert_equal true, searched["ok"]
    assert_equal ["knowledge.md"], searched.fetch("result").map { |link| link.fetch("element_id") }
    assert_equal "letopis 0.7.0\n", shell_output("#{bin}/letopis --version")
  end
end
