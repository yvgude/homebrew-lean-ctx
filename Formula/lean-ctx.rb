class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.20"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "df5a6ce01caf0df7bd6c0dccee8b74571a0e6a40dc96c9ae76791b42dbdbb9fa"
    sha256 cellar: :any_skip_relocation, monterey: "e5c3e81730c6f86ae574f62d1ccb6623779bee39fe93f14b33a4b6139854bd8a"
    sha256 cellar: :any_skip_relocation, arm64_linux: "b56c79e2ca59bb80f459358f2ad50e284a7844c1e38ba1e01219c8fb693ebb30"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "6cdb13e7f60f789f442bd4d83a0f2a85965f15869a35341e1ad33d8ce2c54c28"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "f5c03ed801a0e16e07dbc5a4195acd5bb407b77a864049fd4272de39b9dd9449"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "1de3b19001d92a702574294829410da11930ae080f6326d878395883bc55baf5"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "98b7a288d1a386f4325f93362911730ae814731e112d0b5b8d72791f271c4324"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "2f35242661f7ff94191de9759b8760b65a81eaa5b7c25ab759a878427d166ddf"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5a64327113f568c63baec308e52dbd016734858b62149b6c2a52e78f02e949b1"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "519339bc0d6328da74c3c651deea3d3b0b73d14b37e50cd0b9446d249a5fb1ec"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "33e5485dbf36bc6757e954dbc0e69c0989db957d4969c164b55fb5adb6547b03"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.20/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "356c44506f6354448d4066d753541263beb5dbf5e3079d1c8cb39a6f1091f273"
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
    assert_match "lean-ctx 3.12.20", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
