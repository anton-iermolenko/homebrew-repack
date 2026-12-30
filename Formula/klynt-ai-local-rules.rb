class KlyntAiLocalRules < Formula
  desc "Portable operating rules for Klynt, including goal team cleanup"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/rules/2026.12.37.1/klynt-ai-local-rules-2026.12.37.1.tar.gz"
  sha256 "26cdc502dd38c5fbde1e11187bb4cb5dc5f3f6bd5570001c46c48bab9fb59c6a"
  license "Apache-2.0"
  head "https://github.com/anton-iermolenko/klynt-ai-local.git", branch: "local-main"

  def install
    (libexec/"klynt-ai-local-rules.py").write (tap.path/"scripts/klynt-ai-local-rules.py").read
    source_revision = "rules/#{version}"
    source_revision = Utils.safe_popen_read("git", "rev-parse", "HEAD").strip if build.head?
    system "python3", libexec/"klynt-ai-local-rules.py",
           "bundle", "--source-root", buildpath, "--output", pkgshare/"rules",
           "--version", version.to_s, "--revision", source_revision
    # Stable assets carry the release provenance; HEAD builds do not.
    provenance = buildpath/"source-provenance.json"
    pkgshare.install provenance if provenance.exist?
    (bin/"klynt-ai-local-rules").write <<~SH
      #!/bin/sh
      exec python3 "#{opt_libexec}/klynt-ai-local-rules.py" --bundle "#{opt_pkgshare}/rules" "$@"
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
      --target /path/to/.klynt/rules; use --copy if the Homebrew prefix is unavailable there.
      Reload Klynt after updating rules. Unrelated rules are preserved.
    EOS
  end

  test do
    system bin/"klynt-ai-local-rules", "install", "--target", testpath/"rules"
    assert_equal 7, (testpath/"rules").glob("*.md").length
    output = shell_output("#{bin}/klynt-ai-local-rules status --target '#{testpath}/rules'")
    assert_match '"current": 7', output
    assert_equal 1, (testpath/"rules/07-goal-team-basics.md").read.lines.grep(/^#+ /).length
    system bin/"klynt-ai-local-rules", "uninstall", "--target", testpath/"rules"
    assert_empty (testpath/"rules").glob("*.md")
  end
end
