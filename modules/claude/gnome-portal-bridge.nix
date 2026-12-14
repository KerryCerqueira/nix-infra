{
  perSystem = {pkgs, ...}: {
    packages.gnome-portal-bridge = pkgs.rustPlatform.buildRustPackage {
      pname = "gnome-portal-bridge";
      version = "0.2.2";
      src = pkgs.fetchFromGitHub {
        owner = "patrickjaja";
        repo = "gnome-bridge";
        rev = "ac1e87088c1703b9ef1f9f3e2cc1ea326a11eaae";
        hash = "sha256-mqFT5y11dYWky29ztJ9g85SWSTlGaNvUGMo6MdDU6j8=";
      };
      cargoHash = "sha256-I1TL7OyGc064hJ9nnK4/BNirBau4D0azPyXGQp9j5fk=";
      nativeBuildInputs = [
        pkgs.pkg-config
        pkgs.rustPlatform.bindgenHook
      ];
      buildInputs = [pkgs.pipewire];
      # daemon::tests::fully_closed_peer_is_detected expects POLLHUP the instant
      # it drops one end of a socketpair. Sibling tests spawn `sleep`/`true` on
      # other harness threads; a fork that lands in between duplicates the
      # still-open CLOEXEC fd into the child until its exec, so the socket is
      # not released yet and the zero-timeout poll misses the hang-up. Running
      # the harness single-threaded removes the concurrent forks.
      dontUseCargoParallelTests = true;
      meta = {
        description = "GNOME Wayland portal + PipeWire bridge for Claude Desktop Computer Use";
        homepage = "https://github.com/patrickjaja/gnome-bridge";
        license = pkgs.lib.licenses.mit;
        platforms = pkgs.lib.platforms.linux;
        mainProgram = "gnome-portal-bridge";
      };
    };
  };
}
