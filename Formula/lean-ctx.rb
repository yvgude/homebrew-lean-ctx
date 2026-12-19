class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.25"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "5f17eda70ce3446c67c77cb8cdc9deee9ea74541b8a50278349a90c69938f5cf"
    sha256 cellar: :any_skip_relocation, monterey: "271026c34da09d2a6a839ee2560208e6d042ee347c6f31c326a4a8092cc081f5"
    sha256 cellar: :any_skip_relocation, arm64_linux: "8db4f5d2911384b562673989c90c102f2af847a2111919b07b05d693b6f5c2a9"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "4325c3968d131145ca25668143b07cf60d739370a43fb1242f28e18a6e896ed8"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "ab22bb867c0fc041dec21958c0d576e4eb7da6705e7bba40c707c2bfdd0db965"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "635dfaddfe6bc6f4b591c219ba407633862cf62f201a052a3ee76f154991d99c"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "9901dc2941975bd065ee188d5801faeba1a4ca862db3927eb8d099864379eacb"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "e786203a9d29c977b1100a3c7a2aae26614680cf180a967bc2951f18ab091c2f"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "c4a5dda7decdfde9bd23aa094666a2a34fd25936dc49a802eea500397d5b8a41"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "92570fbd8a7b4cc0ca8d510a3dcfea6bab9521a29cdb93695c13306e608eca81"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b55c43cb926c246e8a8cf594f30278c687ccd03c44e32e26e3c681842eca3a98"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.25/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "54b3efebad0d937182cd13452c20c9cd12c474865098ec34c1e130a0b7dcf940"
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
    assert_match "lean-ctx 3.12.25", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
