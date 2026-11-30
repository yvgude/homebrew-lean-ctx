class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.9"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "c58e087bd675ac6e6481940b3690a8d57ee8f327e11d3b4f262ca09d22a2ef4c"
    sha256 cellar: :any_skip_relocation, monterey: "797e5ab85e1fd1a5255b26014ff2d5decd378f75d5c5e5d7d0e4732461d9dbfb"
    sha256 cellar: :any_skip_relocation, arm64_linux: "b262afa1493eed271fe6960e730950945588b2ed5653f49b953cd0fc24bda3ff"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "01acc7bba1843e4bd2556d518b83b438293c6e0fe3eddeb9727a6dd7460320ed"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "1ddd501d5da6f1e9f15664023d243d96f3548d7908c73b76a2e22c76881f3fbb"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "d203eb8d6acc93e67fb872328b19928faf7c2278554cddf9d91f68dffd9a959e"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "614cff10af87bdd595d8f18d55377c98fa593dc4b00e901b248910862164d71c"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "bc083d0c63b612631a2007b756b21671df4e1205348048bee51dea26b7463000"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "92da1db99870198093e7b545b907720e8379054763e8b7058d3f38db9e1862bc"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "9eb98f1c87a5a51daf2fe270f5a25f96be9186159752403c8fb3e1fea4f776cc"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "24811947724661eed55e2bd6716598b546dcbd8ee26aec7414542ce764eed495"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.9/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "bcca52bf2bef988141e0e70f897257786b4f35b70809fa9171e23187d3d153c4"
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
    assert_match "lean-ctx 3.12.9", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
