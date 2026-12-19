class Snip < Formula
  desc "Filesystem-native snippet library and agent-friendly CLI"
  homepage "https://github.com/gitkeniwo/snip"
  license "MIT"

  # Optional integration with system git for automated backup & history
  uses_from_macos "git"
  on_macos do
    on_arm do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.1/snip-aarch64-apple-darwin.tar.gz"
      sha256 "b0bb254a5f932e533100f67b0c3c5a4100c6f57c19c73cf339c95df5df65e799"
    end

    on_intel do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.1/snip-x86_64-apple-darwin.tar.gz"
      sha256 "bd78803cc23a30bf5c685e8e7117ca86210f451d2edb73eac5c68f02850917e1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.1/snip-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "bd9b6dfa4bed262bbeb65db55c96fbc18f91d09bb85912e3e4367f6f7656d004"
    end

    on_intel do
      url "https://github.com/gitkeniwo/snip/releases/download/v0.7.1/snip-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "edf88b664bec1ab1268b9dbef7842b158686b192cd974c423324deb67ce48326"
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
