class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "280.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.1/llama-swap_v280-local.1_darwin_arm64.tar.gz"
      sha256 "e86af9e87692299f7ea6f0ab0b8ebee8a6d8224d16526688c48b016eb72e1544"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.1/llama-swap_v280-local.1_darwin_amd64.tar.gz"
      sha256 "a4d76ea49c34fd201fa528a4023f29227ab57013159c6c292c79837fd76b127e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.1/llama-swap_v280-local.1_linux_arm64.tar.gz"
      sha256 "a54bb658d031e0594224a3fed10ff3bdd32b044865d566a3fb781cfe9479b91d"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v280-local.1/llama-swap_v280-local.1_linux_amd64.tar.gz"
      sha256 "f1d4d35004c8050adb31809acb9de084ee8bc48419e01aab51fd10f6a0e8646e"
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
