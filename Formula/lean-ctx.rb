class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.21"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "3bf6e4d6e842adfccc2ce24dce4b41b0995e56c4121fe32b45d77db9174215e6"
    sha256 cellar: :any_skip_relocation, monterey: "1db1c3044645c3274948ad5bfec8f0637e0e323a2adc97a2cb12840b731cd8c0"
    sha256 cellar: :any_skip_relocation, arm64_linux: "c18d32fe800303e92d50385045fcd045a32232c21ce607c99a8c817fc1d8d6b7"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ab0c6f350afd638a0acb876b092ddda4f7b880e3d67e6186f92c6f3607cbdbe7"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "ac4673d86f8126141d4fddb45ec7a6a3e82c82b5afd7aaa11a44d8dd2008a0ea"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "169603d0a2ba8ef458ecf8e852123b3bc847dc7a74eab413231c3014f3c9be70"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "9cc8ea87efa4cd3dc5e5ebfb60657073ed151bb0925b62eafdad716cc2671d2f"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "efe006702a9f3c1c4bac5b0875ec48f96ca576f17ac9b8b74d01152dda5b2ee1"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "4afcd2f07a52ea883754e43ae4d5d6418a11a23cf773ae5d7d2877b9509b082f"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "72e3f0975215f7a874599668ce955b86f01c530f16d13f65f9f09171ef61df2b"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4f8f9d282285812bdd45dd03c1b47af8ceb9ef12ea006abd995ad5dc807ebe80"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.21/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "126899d4c3cbb94adae8a2298a9002ef404b54ba4936146da26e672b0b938a92"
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
    assert_match "lean-ctx 3.12.21", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
