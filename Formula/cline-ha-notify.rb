class ClineHaNotify < Formula
  desc "Send Cline CLI notifications to Home Assistant"
  homepage "https://github.com/anton-iermolenko/cline-ha-notify"
  url "https://github.com/anton-iermolenko/cline-ha-notify/releases/download/v0.2.0/cline-ha-notify-0.2.0.tar.gz"
  sha256 "9a26251870ac13371bf171267f175e2ddbcd49e423fac5ea598622f3698ee0eb"
  license "Apache-2.0"

  depends_on "python@3.14"

  def install
    libexec.install "cline_ha_notify.py", "mistake-limit.js"
    (bin/"cline-ha-notify").write <<~SH
      #!/bin/sh
      exec "#{Formula["python@3.14"].opt_bin}/python3.14" "#{opt_libexec}/cline_ha_notify.py" "$@"
    SH
    (bin/"cline-ha-notify").chmod 0755
    pkgshare.install "home-assistant-automation.example.yaml", "settings.example.json"
  end

  test do
    ENV["CLINE_HA_WEBHOOK_FILE"] = (testpath/"missing").to_s
    output = pipe_output("#{bin}/cline-ha-notify", '{"hookName":"agent_end"}', 0)
    assert_match '"cancel": false', output
  end
end
