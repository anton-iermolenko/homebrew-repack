class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "277.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.2/llama-swap_v277-local.2_darwin_arm64.tar.gz"
      sha256 "4e8de155ab53402001d114d0bd84bf4ea01bec81ac722027565c2820834695fd"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.2/llama-swap_v277-local.2_darwin_amd64.tar.gz"
      sha256 "26896c416e26aaab455b5e8a9545145f55c54f47c60d971d6f096cfd8ef9c5a5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.2/llama-swap_v277-local.2_linux_arm64.tar.gz"
      sha256 "c05728b37a03af7994387c3ae3f00348ea8856b3a8a53a2b53bddcd6bbda6e5b"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.2/llama-swap_v277-local.2_linux_amd64.tar.gz"
      sha256 "dc2967bee1f21f8b17321e2d974f48e15068c5883eac696e97558203c14ea4a7"
    end
  end

  conflicts_with "llama-swap", because: "both install the llama-swap executable"

  def install
    bin.install "llama-swap"
    pkgshare.install "config.example.yaml"
    (buildpath/"config.yaml").write "models: {}\n"
    (etc/"llama-swap-local").install "config.yaml"
  end

  def post_install
    (var/"log/llama-swap-local").mkpath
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
