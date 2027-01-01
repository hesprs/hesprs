final: prev:
let
  version = "1.5.0";
  sources = {
    "aarch64-darwin" = prev.fetchurl {
      url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-darwin-aarch64.zip";
      hash = "sha256-8ZTCyXwYzzseVbW+hrzG8x2PthThltomaYbfRAJ+bmc=";
    };
    "aarch64-linux" = prev.fetchurl {
      url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-linux-aarch64.zip";
      hash = "sha256-JPAjC8twdHz0iSAZeiK6TgV9Z2NjgaOnZLanf3Bi8Vk=";
    };
    "x86_64-linux" = prev.fetchurl {
      url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-linux-x64-baseline.zip";
      hash = "sha256-leV+7L4V1FcLA1O60Onu4zZWyKTlM67oZ3ga2+LacB0=";
    };
  };
in
{
  bun = prev.bun.overrideAttrs (old: {
    inherit version;
    src =
      sources.${prev.stdenvNoCC.hostPlatform.system}
        or (throw "Unsupported system: ${prev.stdenvNoCC.hostPlatform.system}");
    passthru = (old.passthru or { }) // {
      inherit sources;
    };
  });
}
