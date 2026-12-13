class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.18"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "144925e44777f1bad6a172b97f556e62494b06466f5c84e1654082a55e000562"
    sha256 cellar: :any_skip_relocation, monterey: "0de10599328fc0b10293b2e632ccfa49021212d2cfde3cf6b389bcb9ca36b2c5"
    sha256 cellar: :any_skip_relocation, arm64_linux: "9ef9306a96d258ab4363965d25024b3c96a04095d0f901bf8ed6b78729fa894d"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "1e2962763b8cf8a272e9037be50b7f7cad6aafd57766e254ae1802186355df7c"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "085d3c9b981b74eb85e886c56ed1e7dbdf86bdd1a6b90cfe5072a4487f3aad20"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "6b73c8dbba1f525110650e8f192820613c990069a67ebfe95e5e9d7aa994b7dc"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "c2a09adf781f764c0c3a6d368d72d27f22d303478861dbae75872b678503e280"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "577472f4172f20a42b897df8c9f5b122ae2469efe160828986ff7d9d7a474863"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a1860aea8334a6f96ea2c48f84f798e24414e783863b967199d0849111c5bc1b"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "1085bc4b4d2837dbe919231764af0fb70df031f23ec32cc5f0c605e2aae43f35"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4e318d0ee891ac191456bf267ef6db9dc7ac7781b508e3d022f2ac8e3047b3d8"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.18/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "d66869d85d8aeda9f70141a282b3037cfeca20530220f1256a6d3b32dc970ccd"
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
    assert_match "lean-ctx 3.12.18", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
