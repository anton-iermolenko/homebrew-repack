class Klynt < Formula
  desc "Local-first coding agent for the CLI and VS Code"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.31/klynt-ai-local-2026.12.31-linux-amd64.tar.gz"
  version "2026.12.31"
  sha256 "c9ce86a1f58675d4bfa3f2beee14d1484e042c2ed69c32926ce15f1a222d9f75"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    libexec.install "bin/klynt"
    (bin/"klynt").write_env_script libexec/"klynt", CLINE_NO_AUTO_UPDATE: "1"
    pkgshare.install "source-provenance.json", "THIRD_PARTY_NOTICES.txt"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/klynt --version").strip
    assert_match "Usage: klynt", shell_output("#{bin}/klynt --help")
    assert_match "THIRD-PARTY SOFTWARE NOTICES AND INFORMATION", (pkgshare/"THIRD_PARTY_NOTICES.txt").read
  end
end
