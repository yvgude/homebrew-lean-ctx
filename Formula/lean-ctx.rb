class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.19"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "30fcb0f4340b3a133ca48e2faa628cb7360e3b3ac579b7dcb444e5f35d8afc34"
    sha256 cellar: :any_skip_relocation, monterey: "15cddb40669c9600a808637faf87e2835161224852572a668336fe70c00ac218"
    sha256 cellar: :any_skip_relocation, arm64_linux: "64f1a90906a17c99a64a9f0c27b40eb426baeb8c7d5b414c4a769ec415f77af1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "4f79ed306f64499016095c03eb6fa54f8a129a2d0ef8fca4f6278aabfc996055"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "4c16e6a0708b81a4b41d01aee0105549b8d92355ceacb4ec54ba2d8b9f084119"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "75b15ff8fda2497d59819dc56a726a87ece3475ec077e994a69af7da902b34c9"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "da8d82d19fe4b5c12574d8aa13942f7b30a1305a4237e5314953b8c4b24296e2"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "a00ba3163eb85b48000284acf79986d1230a2b1d724c13d76a7e8acd94ae3a28"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9a817a2248c08f0b5459ced48f08fa999883e89b346d48f7ac222addcf8d9f98"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "645dae8165ced29141d706d8a46297487e5ac804d088223e3feef2735d330318"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "544621b4aa354142d97ac0cb71fa25be390bf67a5b4206e7005d90b0295b281a"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.19/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "541a7a6cd8580075adb2949621c0fbb5762733be2cc8d906e59749ba4958340d"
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
    assert_match "lean-ctx 3.12.19", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
