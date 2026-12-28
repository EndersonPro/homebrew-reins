# typed: false
# frozen_string_literal: true

# Written and signed by scripts/sign-release.sh, from packaging/reins-hook.rb.in.
class ReinsHook < Formula
  desc "Pairs a phone with this Mac over SSH and serves the Reins loopback gateway"
  homepage "https://github.com/EndersonPro/reins"
  version "0.24.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.24.0/reins-hook_Darwin_x86_64.tar.gz"
      sha256 "54683a6517c3ee53f4d82a3df27ddb9f9f76763c4e60258b6a5973573d21385c"

      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
    if Hardware::CPU.arm?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.24.0/reins-hook_Darwin_arm64.tar.gz"
      sha256 "28c75c26f6e51b31e1278380591aea7d251458f93eac8ab05f287f7eac6d0344"

      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.24.0/reins-hook_Linux_x86_64.tar.gz"
      sha256 "b0e8ec17aa5e67b0b04d6d04ae166b1ebce05c94084186c93e778f0aa88704a6"
      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.24.0/reins-hook_Linux_arm64.tar.gz"
      sha256 "b8cba9214c60a3bf99c362c12524994f7aa40270da14cf7d8de9d565638cb6cc"
      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
  end

  def caveats
    <<~EOS
      Get started:
        reins-hook setup
    EOS
  end

  service do
    run [opt_bin/"reins-hook", "serve"]
    keep_alive true
    log_path var/"log/reins-hook.log"
    error_log_path var/"log/reins-hook.log"
    # brew services runs this under launchd with a minimal PATH
    # (/usr/bin:/bin:/usr/sbin:/sbin), so adb/herdr/tmux resolved via
    # exec.LookPath at runtime silently fail even though they're on the
    # user's interactive shell PATH. Extend it with the locations those
    # tools commonly live in.
    environment_variables PATH: std_service_path_env + ":#{Dir.home}/.local/bin:#{Dir.home}/Library/Android/sdk/platform-tools"
  end

  test do
    system "#{bin}/reins-hook", "version"
  end
end
