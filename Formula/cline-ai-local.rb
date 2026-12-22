class ClineAiLocal < Formula
  desc "Cline coding agent fork for local models"
  homepage "https://github.com/anton-iermolenko/cline-ai-local"
  url "https://github.com/anton-iermolenko/cline-ai-local/releases/download/fork/2026.12.14/cline-ai-local-2026.12.14-linux-amd64.tar.gz"
  version "2026.12.14"
  sha256 "a089178e783d3c8370ac273a449a1aad79f2ff0a4de50239fb2d65f27cc76c6f"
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
