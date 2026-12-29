class Klynt < Formula
  desc "Local-first coding agent for the CLI and VS Code"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.33/klynt-ai-local-2026.12.33-linux-amd64.tar.gz"
  version "2026.12.33"
  sha256 "e56862c30e96a3989c5edf597bc4295cc67a26421e474cc32af87ceb4e5d25ca"
  license "Apache-2.0"

  # The top-level archive is the Linux amd64 build; Apple Silicon Macs
  # override url/sha256 with the darwin-arm64 archive from the same release.
  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.33/klynt-ai-local-2026.12.33-darwin-arm64.tar.gz"
      sha256 "c2c9d7a2c43bb382d3cee06371981e68dc9c08ea467e49aab5d9c95a32048740"
    end
    on_intel do
      odie "Klynt does not publish a macOS Intel build. Install on Apple Silicon or use Linux."
    end
  end

  on_linux do
    depends_on arch: :x86_64
  end

  def install
    libexec.install "bin/klynt"
    (bin/"klynt").write_env_script libexec/"klynt", KLYNT_NO_AUTO_UPDATE: "1"
    pkgshare.install "source-provenance.json", "THIRD_PARTY_NOTICES.txt"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/klynt --version").strip
    assert_match "Usage: klynt", shell_output("#{bin}/klynt --help")
    assert_match "KLYNT_NO_AUTO_UPDATE", (bin/"klynt").read
    assert_match "THIRD-PARTY SOFTWARE NOTICES AND INFORMATION", (pkgshare/"THIRD_PARTY_NOTICES.txt").read
  end
end
