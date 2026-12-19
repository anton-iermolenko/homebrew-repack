class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "284.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.1/llama-swap_v284-local.1_darwin_arm64.tar.gz"
      sha256 "d54eac8472b798ed2fbd31da13f22f4a1918414590e79621620df0d69e9db0b1"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.1/llama-swap_v284-local.1_darwin_amd64.tar.gz"
      sha256 "7192e240f8cae1e9f67857807444bccdf5ccf3fd9e76adf8af56eb864b4d9d5c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.1/llama-swap_v284-local.1_linux_arm64.tar.gz"
      sha256 "1292ae24b7d21c6a0ded307b27b7f51bad78b4bcc9baf65dbaa99e5a000c74df"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.1/llama-swap_v284-local.1_linux_amd64.tar.gz"
      sha256 "db24da29ac9439bf1ce4ef00b5e583557c16d1be5065b14ee9bd3cc83224f4fa"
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
