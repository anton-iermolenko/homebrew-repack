class KlyntHaNotify < Formula
  desc "Send Klynt CLI notifications to Home Assistant"
  homepage "https://github.com/anton-iermolenko/klynt-ha-notify"
  url "https://github.com/anton-iermolenko/klynt-ha-notify/releases/download/v0.3.0/klynt-ha-notify-0.3.0.tar.gz"
  sha256 "4e96bd23809c56d2f3f73c38c0ecd7d24ca50e208960a0f28f97e408f28abca4"
  license "Apache-2.0"

  def install
    libexec.install "klynt_ha_notify.py", "mistake-limit.js"
    (bin/"klynt-ha-notify").write <<~SH
      #!/bin/sh
      exec python3 "#{opt_libexec}/klynt_ha_notify.py" "$@"
    SH
    (bin/"klynt-ha-notify").chmod 0755
    pkgshare.install "home-assistant-automation.example.yaml", "settings.example.json"
  end

  test do
    ENV["KLYNT_HA_WEBHOOK_FILE"] = (testpath/"missing").to_s
    output = pipe_output(bin/"klynt-ha-notify", '{"hookName":"agent_end"}', 0)
    assert_match '"cancel": false', output
  end
end
