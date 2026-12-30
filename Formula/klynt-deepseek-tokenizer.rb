class KlyntDeepseekTokenizer < Formula
  desc "DeepSeek v4.1 token counting plugin for the Klynt CLI"
  homepage "https://github.com/anton-iermolenko/klynt-ai-local"
  url "https://github.com/anton-iermolenko/klynt-ai-local/releases/download/deepseek-tokenizer/2026.12.36.1/klynt-deepseek-tokenizer-2026.12.36.1.tar.gz"
  sha256 "f84fe433e37b2f2ce69824c3331ebcabb2b59c71c2ab24e4f862ebb435f1d9e8"
  license "Apache-2.0"

  depends_on "anton-iermolenko/repack/klynt"

  def install
    libexec.install "setup-deepseek-tokenizer.py"
    pkgshare.install "deepseek-v41-tokenizer.js", "tokenizer.json", "source-provenance.json"
    (bin/"klynt-deepseek-tokenizer").write <<~SH
      #!/bin/sh
      export PATH="#{formula_opt_bin("anton-iermolenko/repack/klynt")}:$PATH"
      exec python3 "#{opt_libexec}/setup-deepseek-tokenizer.py" "#{opt_share}/klynt-deepseek-tokenizer/deepseek-v41-tokenizer.js" "#{opt_share}/klynt-deepseek-tokenizer/tokenizer.json" "$@"
    SH
    (bin/"klynt-deepseek-tokenizer").chmod 0755
  end

  test do
    ENV["KLYNT_DIR"] = (testpath/".klynt").to_s
    ENV["KLYNT_DATA_DIR"] = (testpath/".klynt/data").to_s
    ENV["DO_NOT_TRACK"] = "1"

    output = shell_output("#{bin}/klynt-deepseek-tokenizer install-plugin")
    assert_match "DeepSeek v4.1 tokenizer dictionary installed:", output
    assert_path_exists testpath/".klynt/data/tokenizers/deepseek-v41/tokenizer.json"
  end
end
