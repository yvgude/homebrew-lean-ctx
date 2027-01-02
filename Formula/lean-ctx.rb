class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.33"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "363ad5ee43b2bd12be666a8cf77ead7a8c56a23fcb322197eb7fa142d1c11cde"
    sha256 cellar: :any_skip_relocation, monterey: "9581a897b9692cc85388b01385eec2406e34bfd0959c6607d4a4e1c0f588763f"
    sha256 cellar: :any_skip_relocation, arm64_linux: "156f5cf792d456698d011bc81b013c0d555b26117479f3bd368751461a44263a"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "c4140b93d20adc03210167ae87e7a9b789393058962447b5ddfc86432c62e4f0"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "4ff74531e8fcab1dbaccd68122df53c967400355d01dda37cb423817afa93314"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "679607de3c88fc47f3d734b36383549a1eeb85e089b3c2c6279a1555a201312b"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "4b365fb65d6e1faef5a6b44c631ae9a942804ecb5f726ca24d8ebf5c9194cccd"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "66f19bb4af73a1213de652fb5f9dc46fac3b9a9443973e3933c68d95fb22d285"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "680f6f3f81cb590cd4d760b888de255cffeac44d51436f906e1e09addf5995f5"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "24ddd199267ed87f04fb60f24f77e0dab042a7d02bfcee8e0196e4b7f59a2433"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "261a5885adaf9dfc1782d6edb831f2c483e2de1dfebe3295e10de5b617b21b37"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.33/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "1e2e2f506855aa3941cbdfda6706b0d5f61b00b01622445fa9098e9809e764dd"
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
    assert_match "lean-ctx 3.12.33", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
