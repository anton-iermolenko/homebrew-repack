class ClineAiLocal < Formula
  desc "Cline coding agent fork for local models"
  homepage "https://github.com/anton-iermolenko/cline-ai-local"
  url "https://github.com/anton-iermolenko/cline-ai-local/releases/download/fork/2026.11.1/cline-ai-local-2026.11.1-linux-amd64.tar.gz"
  version "2026.11.1"
  sha256 "e1267acc981763d91209ef0e7fad4e493f5401309505592c6b6e6c6b676ffc19"
  license "Apache-2.0"

  depends_on arch: :x86_64
  depends_on :linux

  conflicts_with "cline", because: "both install the cline executable"

  def install
    libexec.install "bin/cline"
    (bin/"cline").write_env_script libexec/"cline", CLINE_NO_AUTO_UPDATE: "1"
    pkgshare.install "source-provenance.json"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/cline --version").strip
  end
end
