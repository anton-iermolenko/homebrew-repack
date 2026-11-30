class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "277.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.3/llama-swap_v277-local.3_darwin_arm64.tar.gz"
      sha256 "0fcd77955803b7b9e6a29f977c52ce440e58876110062f64ab6a7e5229d03422"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.3/llama-swap_v277-local.3_darwin_amd64.tar.gz"
      sha256 "9c54a1c7be5cd5a2da9a05440b54023d0cda86e62cda2da034e44e55982df4cd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.3/llama-swap_v277-local.3_linux_arm64.tar.gz"
      sha256 "393adf8d5fde89dc6fefeb2505b16995d02aaeeadbe39b46aa6dba199d5b9f0c"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.3/llama-swap_v277-local.3_linux_amd64.tar.gz"
      sha256 "1dde849fc84085a45ebd661f44407707b6842b5bd392e5030c4e371f12fb556c"
    end
  end

  conflicts_with "llama-swap", because: "both install the llama-swap executable"

  def install
    bin.install "llama-swap"
    pkgshare.install "config.example.yaml"
    (buildpath/"config.yaml").write "models: {}\n"
    (etc/"llama-swap-local").install "config.yaml"
  end

  service do
    run [opt_bin/"llama-swap", "-config", etc/"llama-swap-local/config.yaml", "-listen", "127.0.0.1:8080"]
    keep_alive true
    working_dir var
    log_path var/"log/llama-swap-local/stdout.log"
    error_log_path var/"log/llama-swap-local/stderr.log"
  end

  test do
    series, revision = version.to_s.split(".")
    assert_match "version: v#{series}-local.#{revision}", shell_output("#{bin}/llama-swap -version")
    (testpath/"test.yaml").write <<~YAML
      models:
        fixture:
          cmd: "false"
          proxy: http://127.0.0.1:1
          proxyHeaders:
            Authorization: "Bearer package-test"
          serverPassthroughPrefix: "vllm:default"
    YAML
    assert_match "config is valid", shell_output("#{bin}/llama-swap -config #{testpath}/test.yaml -validate")
  end
end
