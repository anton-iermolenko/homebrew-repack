class ClineAiLocal < Formula
  desc "Cline coding agent fork for local models"
  homepage "https://github.com/anton-iermolenko/cline-ai-local"
  url "https://github.com/anton-iermolenko/cline-ai-local/releases/download/fork/2026.11.2/cline-ai-local-2026.11.2-linux-amd64.tar.gz"
  version "2026.11.2"
  sha256 "080b48d6fda03c9153881281fab5e10e3754e50b237207759f9e5791a1b78009"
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
