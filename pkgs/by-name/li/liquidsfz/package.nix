{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  xz,
  libsndfile,
  libjack2,
  readline,
  lv2,
  libGL,
  libx11,
  libxext,
  libxrandr,
  libxcursor,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liquidsfz";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "swesterfeld";
    repo = "liquidsfz";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-5fBz4qM1YfH34/sYGiluV2KeCMdi4zjlPwNAajnD+Zw=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    xz
  ];

  buildInputs = [
    libsndfile
    libjack2
    readline
    lv2
    libGL
    libx11
    libxext
    libxrandr
    libxcursor
  ];

  # upstream defaults to a static-only library
  configureFlags = [
    "--enable-shared"
    "--disable-static"
  ];

  strictDeps = true;
  __structuredAttrs = true;
  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sampler library and JACK/LV2 sampler for the SFZ format";
    homepage = "https://github.com/swesterfeld/liquidsfz";
    changelog = "https://github.com/swesterfeld/liquidsfz/blob/${finalAttrs.src.tag}/NEWS";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ eymeric ];
    mainProgram = "liquidsfz";
    platforms = lib.platforms.linux;
  };
})
