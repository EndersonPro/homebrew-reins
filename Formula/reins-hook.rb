# typed: false
# frozen_string_literal: true

# Written and signed by scripts/sign-release.sh, from packaging/reins-hook.rb.in.
class ReinsHook < Formula
  desc "Pairs a phone with this Mac over SSH and serves the Reins loopback gateway"
  homepage "https://github.com/EndersonPro/reins"
  version "0.23.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.0/reins-hook_Darwin_x86_64.tar.gz"
      sha256 "72c862ae2cd2a08a4533061108e2e1a28cbd9756cffb6d1cb66729af1d73ab23"

      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
    if Hardware::CPU.arm?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.0/reins-hook_Darwin_arm64.tar.gz"
      sha256 "551be60aa18e98ce2044cf4b0eb800d837eaef5f9f72229442fc737d2fddcb00"

      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.0/reins-hook_Linux_x86_64.tar.gz"
      sha256 "8da9bcfe87108299736e7ee9f2174690227049c3249cca8128554837d1ec5cc2"
      define_method(:install) do
        bin.install "reins-hook"
        prefix.install "THIRD_PARTY_NOTICES.md"
      end
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/EndersonPro/homebrew-reins/releases/download/v0.23.0/reins-hook_Linux_arm64.tar.gz"
      sha256 "f45bafa821d52ce5f207e810de6efd4340d5aece8a7a28c214d8aa46f28108ab"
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
