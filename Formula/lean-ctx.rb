class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.23"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "1ada4b6656409e1128d57c396ff294ca631e8dfb42c1461e68b8f89ac03cc39b"
    sha256 cellar: :any_skip_relocation, monterey: "bc6ebebaede1590045edb6e8fc73ae198b66851c78c6dd7b73b95cab4af563e7"
    sha256 cellar: :any_skip_relocation, arm64_linux: "a2a1df11c77517e5535b1f0270ab5fe1afb8300a25c07d674f621d055e9cd269"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "6c928ef3c985425ad931013cba4dc170bf4c4edca2bb54befb677a6072ef1bae"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "2d02fcde63b2d9810f3836f602afda8ca29d6881d0f7c6a8084c8552f8b42985"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "38e552025d9fca15d566473996420c73fbf8ec164d97db3efffd10b768f2ba43"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "24e66f297c28e825f3f9beb7595582001f926b24b491ea3356e7b6ef81014384"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "4fdbf4ab68cd054537c488e85e0b6de638fa2f3cee0dd6344b2d0e4624fdf487"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "8fa859758790a147517658100b3c4ee012c783292d5c5332a46d8197cef52289"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "b30a3d8b0d64c5617ed614aa0d485e468dd958551afea654571a55cc89a294d3"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8d3b68e2d43719ea51dad31acf7b87d77b89672c54f6dd85600f20e42306c83c"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.23/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "14fe29a6e1c0f6f3c56f24cc35accf3d7dc4de2e60aaa7573e05deb6bf74d57e"
      end
    end
  end

  def install
    bin.install "lean-ctx"
    # The signed Cockpit bundle; lean-ctx verifies and imports it from
    # share/lean-ctx/cockpit on the first `lean-ctx cockpit`.
    resource("cockpit").stage do
      (share/"lean-ctx/cockpit").install "channel.json", "channel.sig",
                                         "archive.tar.gz", "manifest.json", "manifest.sig"
    end
  end

  def caveats
    <<~TEXT
      lean-ctx is licensed under Apache-2.0.
      The bundled LeanCTX Cockpit (lean-ctx cockpit) is free to use, including
      commercially, under the LeanCTX Cockpit EULA; it is not open source.
    TEXT
  end

  test do
    assert_match "lean-ctx 3.12.23", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
