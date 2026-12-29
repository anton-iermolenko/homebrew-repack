class KlyntSearxng < Formula
  desc "SearXNG search provider for the Klynt CLI"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/searxng/2026.12.32.1/klynt-searxng-2026.12.32.1.tar.gz"
  sha256 "629d5375623950252e78fc82bea9fffbe399dcfd308fc931588b60b86a35b41e"
  license "Apache-2.0"

  depends_on "anton-iermolenko/repack/klynt"

  def install
    libexec.install "setup-searxng.py"
    pkgshare.install "searxng-search.js", "searxng.example.json", "source-provenance.json"
    (bin/"klynt-searxng").write <<~SH
      #!/bin/sh
      export PATH="#{formula_opt_bin("anton-iermolenko/repack/klynt")}:$PATH"
      exec python3 "#{opt_libexec}/setup-searxng.py" "#{opt_share}/klynt-searxng/searxng-search.js" "$@"
    SH
    (bin/"klynt-searxng").chmod 0755
  end

  test do
    ENV["KLYNT_DIR"] = (testpath/".klynt").to_s
    ENV["KLYNT_DATA_DIR"] = (testpath/".klynt/data").to_s
    ENV["KLYNT_GLOBAL_SETTINGS_PATH"] = (testpath/"global-settings.json").to_s
    ENV["KLYNT_SEARXNG_CONFIG"] = (testpath/"searxng.json").to_s
    ENV["DO_NOT_TRACK"] = "1"

    output = shell_output("#{bin}/klynt-searxng install-plugin")
    assert_match "Web search will fail until it is configured.", output
    assert_match '"webSearchProvider": "searxng"', (testpath/"global-settings.json").read
    refute_path_exists testpath/"searxng.json"
  end
end
