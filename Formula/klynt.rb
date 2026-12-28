class Klynt < Formula
  desc "Local-first coding agent for the CLI and VS Code"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2027.1.1/klynt-ai-local-2027.1.1-linux-amd64.tar.gz"
  version "2027.1.1"
  sha256 "b50fd097c456b1cd316f729b2ddaa813ed4ccfd188426da41a38545d6f88914b"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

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
