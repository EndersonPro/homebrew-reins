# typed: false
# frozen_string_literal: true

# Written and signed by scripts/sign-release.sh, from packaging/reins-hook.rb.in.
class ReinsHook < Formula
  desc "Pairs a phone with this Mac over SSH and serves the Reins loopback gateway"
  homepage "https://github.com/EndersonPro/reins"
  version "0.23.1"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.1/reins-hook_Darwin_x86_64.tar.gz"
      sha256 "c6303a56025503e31f7d7115d2ad9f7a9ca20221db79519b2c179b33a79198e4"

      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
    if Hardware::CPU.arm?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.1/reins-hook_Darwin_arm64.tar.gz"
      sha256 "6e2dc3b8dd81fa4baebe85746f6e1861de63c0b5ef05ab9a81f43d26aebf8353"

      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.1/reins-hook_Linux_x86_64.tar.gz"
      sha256 "986f5e627f90ac0f8275050e781f1e0a9a946f84cb082603311e5081428d69aa"
      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.1/reins-hook_Linux_arm64.tar.gz"
      sha256 "08d2af405952e3734d787dca1f4eb766eda121e38d0dc8c7020bc6b4051fc7a2"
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
