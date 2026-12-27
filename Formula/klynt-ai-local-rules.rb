class KlyntAiLocalRules < Formula
  desc "Portable operating rules for Klynt, including goal team cleanup"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/archive/refs/tags/fork/2026.12.31.tar.gz"
  version "2026.12.31"
  sha256 "476e138223c0ce8c38c7bb8b83857f1a6c6173db348525a18a1caceb4bdbe3e6"
  license "Apache-2.0"
  head "https://github.com/anton-iermolenko/klynt-ai-local.git", branch: "local-main"

  depends_on "python@3.14"

  def install
    (libexec/"klynt-ai-local-rules.py").write (tap.path/"scripts/klynt-ai-local-rules.py").read
    source_revision = "fork/#{version}"
    source_revision = Utils.safe_popen_read("git", "rev-parse", "HEAD").strip if build.head?
    system formula_opt_bin("python@3.14")/"python3.14", libexec/"klynt-ai-local-rules.py",
           "bundle", "--source-root", buildpath, "--output", pkgshare/"rules",
           "--version", version.to_s, "--revision", source_revision
    (bin/"klynt-ai-local-rules").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("python@3.14")}/python3.14" "#{opt_libexec}/klynt-ai-local-rules.py" --bundle "#{opt_pkgshare}/rules" "$@"
    SH
    (bin/"klynt-ai-local-rules").chmod 0755
  end

  def caveats
    <<~EOS
      Activate all seven rules for this Klynt home:
        klynt-ai-local-rules install

      To replace older or customized same-name rules with backups:
        klynt-ai-local-rules install --replace

      Managed links follow Homebrew upgrades. Other Klynt environments can use
      --target /path/to/.cline/rules; use --copy if the Homebrew prefix is unavailable there.
      Reload Klynt after updating rules. Unrelated rules are preserved.
    EOS
  end

  test do
    system bin/"klynt-ai-local-rules", "install", "--target", testpath/"rules"
    assert_equal 7, (testpath/"rules").glob("*.md").length
    output = shell_output("#{bin}/klynt-ai-local-rules status --target '#{testpath}/rules'")
    assert_match '"current": 7', output
    assert_equal 1, (testpath/"rules/07-goal-resource-cleanup.md").read.lines.grep(/^#+ /).length
    system bin/"klynt-ai-local-rules", "uninstall", "--target", testpath/"rules"
    assert_empty (testpath/"rules").glob("*.md")
  end
end
