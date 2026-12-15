final: prev:
let
  version = "0.45.1";

  src = final.fetchFromGitHub {
    owner = "vercel-labs";
    repo = "agent-browser";
    tag = "v${version}";
    hash = "sha256-sPJfYU7CjBs7uht/Ss2wLUjhLUXYbyR5STBf1lSZ0K4=";
  };

  # Upstream 0.41.1 postPatch substitutes "/bin/sleep" in src/native/cdp/obscura.rs, which 0.45.1 no longer contains.
  # Override postPatch with the file set that 0.45.1 actually ships, otherwise upstream's --replace-fail aborts the build.
  whichExe = final.lib.getExe final.which;
  sleepExe = final.lib.getExe' final.coreutils "sleep";
  falseExe = final.lib.getExe' final.coreutils "false";

  # Rebase the upstream dashboard to 0.45.1; its pnpm store hash is unchanged because the lockfile did not change.
  dashboard = prev.agent-browser.passthru.dashboard.overrideAttrs (_: {
    inherit version src;
    pnpmDeps = final.fetchPnpmDeps {
      pname = "agent-browser-dashboard";
      inherit version src;
      pnpm = final.pnpm_11;
      pnpmWorkspaces = [ "dashboard" ];
      fetcherVersion = 4;
      hash = "sha256-gSxTBHR2Fcaq/hUSiOMK5W+6+fLw/D2sCRurXEP8ApI=";
    };
  });

  # Rebase the upstream CLI to 0.45.1, keep the test skip, and point it at the rebuilt dashboard.
  unwrapped = prev.agent-browser.overrideAttrs (old: {
    inherit version src;
    cargoHash = "sha256-WxUq129z7qaVqETCmXxr/ZJbBCwhNDJ/6/o8V17QFyg=";
    doCheck = false;
    postPatch = ''
      substituteInPlace src/doctor/helpers.rs src/install.rs src/native/cdp/chrome.rs src/native/cdp/lightpanda.rs src/native/webdriver/driver.rs src/native/cdp/obscura.rs --replace-fail '"which"' '"${whichExe}"'
      substituteInPlace src/admission.rs src/native/browser.rs --replace-fail '"/bin/sleep"' '"${sleepExe}"'
      substituteInPlace src/native/e2e_tests.rs --replace-fail '"/bin/false"' '"${falseExe}"'
    '';
    passthru = (old.passthru or { }) // {
      inherit dashboard;
    };
  });
in
{
  # Keep the FHS wrapper so a runtime-downloaded Chrome finds its libraries on NixOS.
  agent-browser = final.buildFHSEnv {
    pname = "agent-browser";
    inherit version;
    targetPkgs = pkgs: [
      unwrapped
      pkgs.which
      pkgs.zen
      pkgs.alsa-lib
      pkgs.atk
      pkgs.at-spi2-atk
      pkgs.cairo
      pkgs.cups
      pkgs.dbus
      pkgs.expat
      pkgs.fontconfig
      pkgs.dejavu_fonts
      pkgs.glib
      pkgs.nspr
      pkgs.nss
      pkgs.pango
      pkgs.systemd
      pkgs.libdrm
      pkgs.libgbm
      pkgs.libxkbcommon
      pkgs.libx11
      pkgs.libxcb
      pkgs.libxcomposite
      pkgs.libxdamage
      pkgs.libxext
      pkgs.libxfixes
      pkgs.libxrandr
    ];
    runScript = "${unwrapped}/bin/agent-browser";
    meta = {
      description = "Headless browser automation CLI for AI agents";
      homepage = "https://github.com/vercel-labs/agent-browser";
      license = final.lib.licenses.asl20;
      mainProgram = "agent-browser";
      platforms = final.lib.platforms.linux;
    };
  };
}
