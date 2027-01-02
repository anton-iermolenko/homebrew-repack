class Klynt < Formula
  desc "Local-first coding agent for the CLI and VS Code"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2027.1.1/klynt-ai-local-2027.1.1-linux-amd64.tar.gz"
  version "2027.1.1"
  sha256 "2e4a360e99b4b808f366934f29fa7fc2fbc0d8c41bb0ee483c9dd227e03ebae6"
  license "Apache-2.0"

  # The top-level archive is the Linux amd64 build; Apple Silicon Macs
  # override url/sha256 with the darwin-arm64 archive from the same release.
  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2027.1.1/klynt-ai-local-2027.1.1-darwin-arm64.tar.gz"
      sha256 "72c269e294b667c09af236e11628d8d9f2b03c5604f2b771a54d6d9a18da6d3a"
    end
    on_intel do
      odie "Klynt does not publish a macOS Intel build. Install on Apple Silicon or use Linux."
    end
  end

  on_linux do
    depends_on arch: :x86_64
  end

  def install
    bin.install "bin/klynt"
    pkgshare.install "source-provenance.json", "THIRD_PARTY_NOTICES.txt"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/klynt --version").strip
    assert_match "Usage: klynt", shell_output("#{bin}/klynt --help")
    assert_match "THIRD-PARTY SOFTWARE NOTICES AND INFORMATION", (pkgshare/"THIRD_PARTY_NOTICES.txt").read
  end
end
