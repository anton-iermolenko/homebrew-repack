class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "284.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.2/llama-swap_v284-local.2_darwin_arm64.tar.gz"
      sha256 "2a1858aa0f1bc1fd45c95aa4fbc8d84e9297c39c8dcf42cc1258a1a42bd63021"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.2/llama-swap_v284-local.2_darwin_amd64.tar.gz"
      sha256 "e6666075dd14f5331cb599829d800ba5a418e913c30f97ab4c597eae6c8b43d3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.2/llama-swap_v284-local.2_linux_arm64.tar.gz"
      sha256 "244db02649095186f22ae638ad076b94222461a6459bb3b0b07a71ec9116a07c"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v284-local.2/llama-swap_v284-local.2_linux_amd64.tar.gz"
      sha256 "35e60e622ef011485cb6884630d3dfe401d843cad3d38b02d4b20c4e84db62c8"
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
