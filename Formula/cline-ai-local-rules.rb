class ClineAiLocalRules < Formula
  desc "Portable operating rules for Cline AI Local, including goal team cleanup"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/archive/refs/tags/fork/2026.12.14.tar.gz"
  version "2026.12.14"
  sha256 "a3d1df8cd5012979a83f593d77083c5def4b20d8b4ba95a674894df9575b291d"
  license "Apache-2.0"
  head "https://github.com/anton-iermolenko/klynt-ai-local.git", branch: "local-main"

  depends_on "python@3.14"

  def install
    (libexec/"cline-ai-local-rules.py").write (tap.path/"scripts/cline-ai-local-rules.py").read
    source_revision = "fork/#{version}"
    source_revision = Utils.safe_popen_read("git", "rev-parse", "HEAD").strip if build.head?
    system formula_opt_bin("python@3.14")/"python3.14", libexec/"cline-ai-local-rules.py",
           "bundle", "--source-root", buildpath, "--output", pkgshare/"rules",
           "--version", version.to_s, "--revision", source_revision
    (bin/"cline-ai-local-rules").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("python@3.14")}/python3.14" "#{opt_libexec}/cline-ai-local-rules.py" --bundle "#{opt_pkgshare}/rules" "$@"
    SH
    (bin/"cline-ai-local-rules").chmod 0755
  end

  def caveats
    <<~EOS
      Activate all seven rules for this Cline home:
        cline-ai-local-rules install

      To replace older or customized same-name rules with backups:
        cline-ai-local-rules install --replace

      Managed links follow Homebrew upgrades. Other Cline environments can use
      --target /path/to/.cline/rules; use --copy if the Homebrew prefix is unavailable there.
      Reload Cline after updating rules. Unrelated rules are preserved.
    EOS
  end

  test do
    system bin/"cline-ai-local-rules", "install", "--target", testpath/"rules"
    assert_equal 7, (testpath/"rules").glob("*.md").length
    output = shell_output("#{bin}/cline-ai-local-rules status --target '#{testpath}/rules'")
    assert_match '"current": 7', output
    assert_equal 1, (testpath/"rules/07-goal-resource-cleanup.md").read.lines.grep(/^#+ /).length
    system bin/"cline-ai-local-rules", "uninstall", "--target", testpath/"rules"
    assert_empty (testpath/"rules").glob("*.md")
  end
end
