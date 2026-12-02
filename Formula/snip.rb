class Snip < Formula
  desc "Filesystem-native snippet library and agent-friendly CLI"
  homepage "https://github.com/gitkeniwo/snip"
  license "MIT"

  # Optional integration with system git for automated backup & history
  uses_from_macos "git"
  on_macos do
    on_arm do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.0/snip-aarch64-apple-darwin.tar.gz"
      sha256 "72f5f84cfb48cab7eab83c33ec50170b6c5fbc8346bbb233d71d66c0ff4df1f9"
    end

    on_intel do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.0/snip-x86_64-apple-darwin.tar.gz"
      sha256 "afdf00c7321bc4a97283f7dd04a75bcdef7be2a675844c3830915884e7237717"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.0/snip-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "dbddcfa8929cdd23e5a85a02f7b95fb4e35a13c807f8482a918ce5bae0dae7c9"
    end

    on_intel do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.0/snip-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "69e6c3a8b755ec2012939f77a1483ddfa2fe17e91466c76eadf4b723793dc28a"
    end
  end

  def install
    bin.install "snip"
    man1.install Dir["man/*.1"]
    man5.install Dir["man/*.5"]
    man7.install Dir["man/*.7"]
    generate_completions_from_executable(bin/"snip", "completion")
  end

  def caveats
    <<~EOS
      Optional integrations:
        - Git: Automated backup & version control (uses system 'git')
        - Editor: Interactive editing uses $EDITOR, $VISUAL, or 'vi'
        - VS Code: TUI 'v' shortcut & `snip open` use 'code' CLI (configurable via `snip config set vscode_cmd <cmd>`)
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/snip --version")

    library = testpath/"Main.sniplib"
    system bin/"snip", "init", library, "--name", "Main"
    assert_path_exists library/"snip.toml"

    (testpath/"hello.sh").write "echo hello\n"
    system bin/"snip", "--library", library, "create",
           "--title", "Hello",
           "--language", "bash",
           "--content-file", testpath/"hello.sh"

    output = shell_output("#{bin}/snip --library #{library} --output json list")
    assert_match "Hello", output
  end
end
