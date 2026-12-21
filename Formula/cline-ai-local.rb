class ClineAiLocal < Formula
  desc "Cline coding agent fork for local models"
  homepage "https://github.com/anton-iermolenko/cline-ai-local"
  url "https://github.com/anton-iermolenko/cline-ai-local/releases/download/fork/2026.12.11/cline-ai-local-2026.12.11-linux-amd64.tar.gz"
  version "2026.12.11"
  sha256 "a313f32491766198115682c77f47cded79dc33a425fe9896323821d89bb7b8aa"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  conflicts_with "cline", because: "both install the cline executable"

  def install
    libexec.install "bin/cline"
    (bin/"cline").write_env_script libexec/"cline", CLINE_NO_AUTO_UPDATE: "1"
    pkgshare.install "source-provenance.json", "THIRD_PARTY_NOTICES.txt"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/cline --version").strip
    assert_match "THIRD-PARTY SOFTWARE NOTICES AND INFORMATION", (pkgshare/"THIRD_PARTY_NOTICES.txt").read
  end
end
