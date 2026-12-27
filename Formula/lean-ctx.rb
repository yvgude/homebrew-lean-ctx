class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.30"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "3e763680b0516780ccdbc59e22f5a851a4abecdbd4e2e3426c61ed4ed8b5a39a"
    sha256 cellar: :any_skip_relocation, monterey: "b193dba95a8744da18e5b6dfdbb97cc9e539a55c2e5bd7e99b07b00dd8c22c26"
    sha256 cellar: :any_skip_relocation, arm64_linux: "b028ccc59834b1340c040d514eb8c6c572eba07c386f1651432b228d64b4c601"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "41315a3330c111c01779e5330c99f1bb4e55c588c1774c53f19c2b234c3499b0"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "4eff5cfc63955719ec88d8f8ccf0cc3b7e20cf55e5bc090900be6d71b3f389e7"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "27190c435b9bf236c989b77853a7f3882e3aa4244c5f31de76e177290019cf17"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "8bb9487b9187ab52397bf4a284573aaf31bc885f0087dfc55f4cacf242da4522"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "d9af68f3d965ac84cdc93eedd6ad4fa35531f14492d28bf1c7b3b4a61f12c5e5"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3338530b965c105712ef073a3f45fe0435f84b782244690e81f200c62317c89d"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "650a013f0e3ce473971832cb6ce15274ab47219c3b9fd5b8387662bc460d2b25"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "223e7426a36e344933ca00bcc903b13f8c21b4f5896beb84288cbe86de449ca3"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.30/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "83b5a6242bb486b1cec4c0e4d7a86a5604df57b17d9a0a4ddc0088d01e972949"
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
    assert_match "lean-ctx 3.12.30", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
