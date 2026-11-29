#!/usr/bin/env bash
set -euo pipefail

tag=${1:?usage: update-llama-swap.sh TAG PACKAGE_VERSION}
version=${2:?usage: update-llama-swap.sh TAG PACKAGE_VERSION}
[[ $tag =~ ^v[0-9]+-local\.[0-9]+$ ]] || { echo "Invalid release tag" >&2; exit 1; }
[[ $version =~ ^[0-9]+\.[0-9]+$ ]] || { echo "Package version must be SERIES.REVISION" >&2; exit 1; }
expected_version=${tag#v}
expected_version=${expected_version/-local./.}
[[ $version == "$expected_version" ]] || { echo "Package version must match release tag: $expected_version" >&2; exit 1; }
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
base="https://github.com/anton-iermolenko/llama-swap/releases/download/$tag"
curl --fail --location --silent --show-error "$base/SHA256SUMS" -o "$scratch/SHA256SUMS"
for platform in darwin_arm64 darwin_amd64 linux_arm64 linux_amd64; do
  file="llama-swap_${tag}_${platform}.tar.gz"
  curl --fail --location --silent --show-error "$base/$file" -o "$scratch/$file"
  expected=$(awk -v name="$file" '$2 == name {print $1}' "$scratch/SHA256SUMS")
  [[ $expected =~ ^[a-f0-9]{64}$ ]] || { echo "Missing checksum for $file" >&2; exit 1; }
  actual=$(shasum -a 256 "$scratch/$file" | cut -d ' ' -f 1)
  [[ $actual == "$expected" ]] || { echo "Checksum mismatch for $file" >&2; exit 1; }
  printf '%s\n' "$actual" > "$scratch/$platform.sha256"
done
mkdir -p "$root/Formula"
render() {
  local class=$1 destination=$2 versioned=$3
  {
    cat <<EOF
class $class < Formula
  desc "Model lifecycle proxy with upstream headers and native server passthrough"
  homepage "https://github.com/anton-iermolenko/llama-swap"
  version "$version"
  license "MIT"

EOF
    for os in macos linux; do
      [[ $os == macos ]] && archive_os=darwin || archive_os=linux
      printf '  on_%s do\n' "$os"
      for arch in arm intel; do
        [[ $arch == arm ]] && archive_arch=arm64 || archive_arch=amd64
        platform="${archive_os}_${archive_arch}"
        printf '    on_%s do\n' "$arch"
        printf '      url "%s/llama-swap_%s_%s.tar.gz"\n' "$base" "$tag" "$platform"
        printf '      sha256 "%s"\n' "$(cat "$scratch/$platform.sha256")"
        printf '    end\n'
      done
      printf '  end\n\n'
    done
    if [[ $versioned == yes ]]; then
      printf '  keg_only :versioned_formula\n\n'
    else
      printf '  conflicts_with "llama-swap", because: "both install the llama-swap executable"\n\n'
    fi
    cat <<'EOF'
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
EOF
  } > "$destination"
}
render LlamaSwapLocal "$scratch/current.rb" no
render "LlamaSwapLocalAT${version//./}" "$scratch/versioned.rb" yes
versioned_formula="$root/Formula/llama-swap-local@$version.rb"
if [[ -e $versioned_formula ]] && ! cmp -s "$scratch/versioned.rb" "$versioned_formula"; then
  echo "Refusing to replace an existing pinned formula; publish a new revision" >&2
  exit 1
fi
cp "$scratch/current.rb" "$root/Formula/llama-swap-local.rb"
cp "$scratch/versioned.rb" "$versioned_formula"
printf 'Updated llama-swap-local %s from %s\n' "$version" "$tag"
