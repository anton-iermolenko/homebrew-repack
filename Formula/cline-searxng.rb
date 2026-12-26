class ClineSearxng < Formula
  desc "SearXNG search provider for the Cline AI Local CLI"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/fork/2026.12.20/klynt-searxng-2026.12.20.tar.gz"
  sha256 "857d9f3baaa308258b1896cfbf2460363c9773a212292e7c4b5b919d350dc4cc"
  license "Apache-2.0"

  depends_on "anton-iermolenko/repack/klynt"
  depends_on "python@3.14"

  def install
    libexec.install "setup-searxng.py"
    pkgshare.install "searxng-search.js", "searxng.example.json", "source-provenance.json"
    (bin/"cline-searxng").write <<~SH
      #!/bin/sh
      export PATH="#{formula_opt_bin("anton-iermolenko/repack/klynt")}:$PATH"
      exec "#{formula_opt_bin("python@3.14")}/python3.14" "#{opt_libexec}/setup-searxng.py" "#{opt_share}/cline-searxng/searxng-search.js" "$@"
    SH
    (bin/"cline-searxng").chmod 0755
  end

  test do
    ENV["CLINE_DIR"] = (testpath/".cline").to_s
    ENV["CLINE_DATA_DIR"] = (testpath/".cline/data").to_s
    ENV["CLINE_GLOBAL_SETTINGS_PATH"] = (testpath/"global-settings.json").to_s
    ENV["CLINE_SEARXNG_CONFIG"] = (testpath/"searxng.json").to_s
    ENV["DO_NOT_TRACK"] = "1"

    output = shell_output("#{bin}/cline-searxng install-plugin")
    assert_match "Web search will fail until it is configured.", output
    assert_match '"webSearchProvider": "searxng"', (testpath/"global-settings.json").read
    refute_path_exists testpath/"searxng.json"
  end
end
