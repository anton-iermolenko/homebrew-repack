class LlamaSwapLocal < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "277.4"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.4/llama-swap_v277-local.4_darwin_arm64.tar.gz"
      sha256 "0bcc2c96024254c2248332c66cb98ec59f1cfaac94507ee555805da7a930ffce"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.4/llama-swap_v277-local.4_darwin_amd64.tar.gz"
      sha256 "57b6e0307506dc3bd2b9ad294bbf79ac75b7ddba6688711352107892a5ace23f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.4/llama-swap_v277-local.4_linux_arm64.tar.gz"
      sha256 "579b46ecd98f41b38c1c7a72599913b1034ee7a864d05d5085b0ae245a772cb9"
    end
    on_intel do
      url "https://github.com/anton-iermolenko/llama-swap/releases/download/v277-local.4/llama-swap_v277-local.4_linux_amd64.tar.gz"
      sha256 "50c8d73b7720401d537fb35d5c71fa00ac1e4874a3b43d00413b14f84ab9f802"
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
