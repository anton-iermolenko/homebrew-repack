class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "280.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.2/llama-swap_v280-local.2_darwin_arm64.tar.gz"
      sha256 "8324a512b59c620a30907017ce2c28a089d01551be08d2a3856c97c935061bfa"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.2/llama-swap_v280-local.2_darwin_amd64.tar.gz"
      sha256 "385558b8a001511bbe1f47d9c2041fd24775c473d0b74b4b703046afcc31ca04"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.2/llama-swap_v280-local.2_linux_arm64.tar.gz"
      sha256 "57a4c3590582da5735fa3a3a8eb5fe2865573ce4a931239af7864723103cbddb"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.2/llama-swap_v280-local.2_linux_amd64.tar.gz"
      sha256 "bab48315b6b0b1ebbbaf0bad1d12cda2f2b9830ac391011776c44d5ff85b825d"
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
