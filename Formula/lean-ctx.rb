class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.29"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "a03f760271608b8adcfc0c54b4bf2e54832dd67b90f5a2f4b56a5e2b147eeded"
    sha256 cellar: :any_skip_relocation, monterey: "e4e7a6ea2b325d8f0a42560f2b9b0c0742e8b8260f40aea088e03820f9051c0e"
    sha256 cellar: :any_skip_relocation, arm64_linux: "2ee2c5adeecabf07971236432ccee61599c01a277a6bbfe9545396c2d52a9013"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "a8f46c5fdd13d7589444c679d94fafa0cf9cd24d1748147a6007a9ebcc1f0f0b"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "b33e5b943a21dbc1a6e4c1a0e7aafbc0f2a68d4c70e6fc816bdcf8601965fd25"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "d4f49817819d8bde4b53e529c4b115b2e42c238004b6604e373f49dec5928bd0"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "4529ecd66407d42b59f9124bea5b0d588929e4805b50b151fc6ff08046a93e18"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "234bdea828eec969fc59f49b2a0e91b57cb8dff5cff9131001e4302cd0f51119"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "c4812e53a39afd3c73cfd2034ebc81cf26b822f6e69093a899dce279d007c6ff"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "6a8d2afecfe1029cb6b37ab90614e9fc031e0d9030cf5a7ddf8f292e7d9ea409"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9b5a36de77aa89aade3679c957364eebad9d4d923d751d83f3376af747cfb802"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.29/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "9b7a66261ff5b42ed6e2a78fe845b62cfa3c409a3317819eaaf6789e06d911c9"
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
    assert_match "lean-ctx 3.12.29", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
