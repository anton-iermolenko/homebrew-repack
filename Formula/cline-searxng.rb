class ClineSearxng < Formula
  desc "SearXNG search provider for the Cline AI Local CLI"
  homepage "https://github.com/anton-iermolenko/cline-ai-local"
  url "https://github.com/anton-iermolenko/cline-ai-local/releases/download/searxng/2026.11.2.1/cline-searxng-2026.11.2.1.tar.gz"
  sha256 "cb3dbe017c1c55b17a46385ea8055953282d21c9f1555b06e72c18cf605e3396"
  license "Apache-2.0"

  depends_on "anton-iermolenko/repack/cline-ai-local"
  depends_on "python@3.14"

  def install
    libexec.install "setup-searxng.py"
    pkgshare.install "searxng-search.js", "searxng.example.json", "source-provenance.json"
    (bin/"cline-searxng").write <<~SH
      #!/bin/sh
      export PATH="#{Formula["anton-iermolenko/repack/cline-ai-local"].opt_bin}:$PATH"
      exec "#{Formula["python@3.14"].opt_bin}/python3.14" "#{opt_libexec}/setup-searxng.py" "#{opt_share}/cline-searxng/searxng-search.js" "$@"
    SH
    (bin/"cline-searxng").chmod 0755
  end

  test do
    ENV["CLINE_DIR"] = (testpath/".cline").to_s
    ENV["CLINE_DATA_DIR"] = (testpath/".cline/data").to_s
    ENV["CLINE_GLOBAL_SETTINGS_PATH"] = (testpath/"global-settings.json").to_s
    ENV["CLINE_SEARXNG_CONFIG"] = (testpath/"searxng.json").to_s
    ENV["DO_NOT_TRACK"] = "1"

    output = shell_output("#{bin}/cline-searxng")
    assert_match "Web search will fail until it is configured.", output
    assert_match '"webSearchProvider": "searxng"', (testpath/"global-settings.json").read
    refute_path_exists testpath/"searxng.json"
  end
end
