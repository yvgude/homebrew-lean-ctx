class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.10"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "120ea57023fdc0da125f88284dcb7324485e1b8923951c78dd0d2d7a9eb85448"
    sha256 cellar: :any_skip_relocation, monterey: "1877ecd753b78ce30cb184d059bf20a845fb2fdd67510562482d4f0961fa4455"
    sha256 cellar: :any_skip_relocation, arm64_linux: "e17f40ffd61903fddca38a69ac45211ddd2b5ce96f4984bd5263c942764309aa"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "b3243b3c525369fc9d9fdca70ccd5abf67b6761959fb5bc482226a0cca4971f6"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "d794bb250389657cf5840a599d2ac777f5123207af0fd6eb7ee6ce7ad729d712"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "624a4701ed3d87ab9506fd44f40be8bf770ee18cc157de1326ac3e0405754033"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "344c76f5b96d3e04feb88752e84d8bff265d6d37f65ce51a78c3beb8a88bcc19"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "2b47ecf6ab95189f8150bb79e6025c36347ab9a848ff8cd74014f71a1e9d55a2"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "25163773963dd9a0efa4ab729b7033deccd2c1c9a3fc79d9fb4d01423c4af7b2"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "1a15d82615d32cb98179616de11e5de44e173f61a8756bb68439516a5473abe4"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5d080ce7bdb0bdfca69bd5ad1edc7a388cbb6a3f9fa08bb21151a15e25673189"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.10/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "114e88c7f575553397543b776410503fd8d05af81559c21b74891cc2133232af"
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
    assert_match "lean-ctx 3.12.10", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
