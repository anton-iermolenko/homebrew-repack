class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "288.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v288-local.1/llama-swap_v288-local.1_darwin_arm64.tar.gz"
      sha256 "7eb42ca3b82dac3ddcb6ff3ff202e292187309621b3f1a0cb59a3cd93089f838"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v288-local.1/llama-swap_v288-local.1_darwin_amd64.tar.gz"
      sha256 "b54542010725e4f11ac29cc8c2b115570efb2a095c019625ec458f50804e02ba"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v288-local.1/llama-swap_v288-local.1_linux_arm64.tar.gz"
      sha256 "cf9786e29e9661d6e3abd9865695e61c49da6e124b9b6ae0d647af62f4c2ff27"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v288-local.1/llama-swap_v288-local.1_linux_amd64.tar.gz"
      sha256 "c558250b27e2b0cc81b66e03efb055fd8461144a3cc4f59813bff8da07086546"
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
