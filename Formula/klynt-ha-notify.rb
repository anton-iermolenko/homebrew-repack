class KlyntHaNotify < Formula
  desc "Send Klynt CLI notifications to Home Assistant"
  homepage "https://github.com/anton-iermolenko/klynt-ha-notify"
  url "https://github.com/anton-iermolenko/klynt-ha-notify/releases/download/v0.3.1/klynt-ha-notify-0.3.1.tar.gz"
  sha256 "1acc19b1a467bfb17a8424df4e45e5d99a797758421e85b4b584306d3c4b691d"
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
