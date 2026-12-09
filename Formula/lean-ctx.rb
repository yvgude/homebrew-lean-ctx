class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.16"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "28e3e35a949506db30b8194fd81f0ac89ed0e427f65b7fa261ee29d4f08496f6"
    sha256 cellar: :any_skip_relocation, monterey: "85918d24eaec5e6c0607e2395ee8bcd1443995ba10f2b67dd96fc0263b5b2e35"
    sha256 cellar: :any_skip_relocation, arm64_linux: "3356b6d8f6b20979065f9e5c353a92a559f867587a40f1d06f24b2cf750313b1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "f809183eb2d6c47be3431ff55c74cd7441f712d6119556cb26c17c49d35fc00a"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "1c796c97a8a9054bdd6ea52119b4b56c19bcd80fb8a6ffe70c6af6b9eefc5bf3"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "b555e9ab34cdfc27dc4d0e874f21b07bca8207a62809aa37061c90117fe76e0b"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "a27d5363b337ca10a72478ed517d0380db072dc446f5d19b4477c27f35029dc6"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "9b4adca63e128d2b67975dfa78da1eb5ec9d261b2f2e18d066753a8346c735ab"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7697a5f06d89514a6438ddad081c59dffdce7927a5cb0fd0cfb062efdeab077e"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "b34adf600a3368a26012f45761b5097f022bf6384849a6d0f3ceb93421e7e295"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "28e65ed61992533c7a818e68c92e0f124d377794e279b053341e0c1184a43cef"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.16/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "742e77f09d6433af543743f948b2323315846f1f977ee9e3b87a7631053a693e"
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
    assert_match "lean-ctx 3.12.16", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
