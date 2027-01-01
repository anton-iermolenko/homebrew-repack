class Klynt < Formula
  desc "Local-first coding agent for the CLI and VS Code"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.45/klynt-ai-local-2026.12.45-linux-amd64.tar.gz"
  version "2026.12.45"
  sha256 "bba1d9534ec9c8d2820106371533873c1375ea88a5ce2cff37ae6df7293276e7"
  license "Apache-2.0"

  # The top-level archive is the Linux amd64 build; Apple Silicon Macs
  # override url/sha256 with the darwin-arm64 archive from the same release.
  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.45/klynt-ai-local-2026.12.45-darwin-arm64.tar.gz"
      sha256 "b92b9e1d0f88fcbacbf1ecd2f6475d737c8b9b22c5e5409c2db29b31e4507f0f"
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
