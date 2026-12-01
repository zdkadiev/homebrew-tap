class Letopis < Formula
  desc "Source-linked project memory for AI coding agents"
  homepage "https://github.com/zdkadiev/letopis"
  license "MIT"

  uses_from_macos "git" => :test

  on_macos do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.0/letopis-0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "bd246a066ce7690266901aa03100689834114d62cd7d3598ad2a417d971693e2"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.0/letopis-0.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "fa18b54753eef9a47cf5d3d5ba515d9c5fe5547fe400a2d524168c744fc140d5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.0/letopis-0.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "1eed0525d13355daa1eb026e2c4d007a327d33e4526a1af756591851a87c4ddb"
    end
    on_intel do
      url "https://github.com/zdkadiev/letopis/releases/download/v0.5.0/letopis-0.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "658fc3228da8f10eb514b35d8ab75ed72bdd650e0a8a868af2f91bb494fd1021"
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
    assert_equal "letopis 0.5.0\n", shell_output("#{bin}/letopis --version")
  end
end
