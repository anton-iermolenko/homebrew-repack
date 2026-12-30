class Klynt < Formula
  desc "Local-first coding agent for the CLI and VS Code"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.37/klynt-ai-local-2026.12.37-linux-amd64.tar.gz"
  version "2026.12.37"
  sha256 "d87b2ed92f0bc9b3bdc38a2c7e2a17360ca11b7ddc685de6a4cbe8f72df4b73d"
  license "Apache-2.0"

  # The top-level archive is the Linux amd64 build; Apple Silicon Macs
  # override url/sha256 with the darwin-arm64 archive from the same release.
  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.37/klynt-ai-local-2026.12.37-darwin-arm64.tar.gz"
      sha256 "64174502a5431c751dd2f15063dfc23733324f90498fd4eabab2c7cb8ae6e36b"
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
