class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.15"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "9daca9770b8853a7614bec6a2bf5491e327c89fd68951bbcf0fddc4b16feafa7"
    sha256 cellar: :any_skip_relocation, monterey: "c7b82696ef91e5e132bb4b0e6ffdd4cd35e18315474ea304793b233f0199c4c2"
    sha256 cellar: :any_skip_relocation, arm64_linux: "af8e9a3e5dd3562ff739ce995373eeadc6576e8290071fc8b3d3267d10857924"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ab965c5cb05cb07f5e91b46dab8e4d44c1d49c0d4d1c16c0f6fac279a7b9f685"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "edde6745417f70ea9ac2b5ec48b8661204b2ddad9331fa8b8d408838479598fc"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "974eb1926e7dcf17649a4a1d1aafb9bcbb775ceb037e1d10d7cd120d363f69d2"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "68f173eb364056c691bd5c78a060ebbd2a2e5a203a6343346df6b81d53e0bd9d"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "d82578fa81fa32345e7d75d2142e02c88bc63d4cb6b3d2bbd641514e74daeff7"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9472fb1b648666000d96fcbb557e7ac7081a039d28f46f2a0293089155cba9ac"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "ea95f34f5b2a4e91abff8e51953c1efdde5b87c3c141f9fcde697c1c63c358f0"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ea18cd048e7c966a9174680a46e2a8a5b4b57e01df6b750a855518198b127fae"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.15/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "f73b5b033953cff21fbe45f15bdc72614bbfbd3aae79282754340c862f9cf78a"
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
    assert_match "lean-ctx 3.12.15", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
