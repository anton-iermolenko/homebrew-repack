class Klynt < Formula
  desc "Local-first coding agent for the CLI and VS Code"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.39/klynt-ai-local-2026.12.39-linux-amd64.tar.gz"
  version "2026.12.39"
  sha256 "0257bcb978fd39e868dd72ccbbb6fe9830c7c84fbe89bc07dac4616ca40b2e5b"
  license "Apache-2.0"

  # The top-level archive is the Linux amd64 build; Apple Silicon Macs
  # override url/sha256 with the darwin-arm64 archive from the same release.
  # 2026.12.39 ships no darwin archive (the macOS build is not part of this
  # release); the Apple Silicon path fails explicitly until the asset is
  # published and the url/sha256 override is restored here.
  on_macos do
    on_arm do
      odie "Klynt 2026.12.39 has no macOS build yet. Use Linux, or wait for the next release."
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
