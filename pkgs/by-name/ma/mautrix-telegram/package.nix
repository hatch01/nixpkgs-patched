{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  olm,
  nixosTests,
  versionCheckHook,
  withGoolm ? false,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-telegram";
  version = "26.11";
  # Git tags use a different version scheme from the bridge's reported version.
  tag = "v0.2611.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "telegram";
    inherit (finalAttrs) tag;
    hash = "sha256-z3jfjQyh47scBjHNThLn5DluSSS4fT21NAibWyD5Iqc=";
  };

  vendorHash = "sha256-byvTXR7gy6b/TIVfJ8bwMC/D9vqn6iwjoxBE1gkBNBc=";

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  # The resulting binary links to libstdc++ as well as libolm.
  buildInputs = (lib.optional (!withGoolm) olm) ++ [ stdenv.cc.cc.lib ];

  # Run the bridge's offline tests, not the vendored Telegram client's
  # integration suite, which also exercises the live Telegram API.
  checkPhase = ''
    runHook preCheck
    go test ./pkg/connector/telegramfmt ./pkg/connector/waveform
    runHook postCheck
  '';
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.mautrix-telegram = nixosTests.mautrix-telegram;

  tags = lib.optional withGoolm "goolm";

  meta = {
    homepage = "https://github.com/mautrix/telegram";
    changelog = "https://github.com/mautrix/telegram/releases/tag/${finalAttrs.tag}";
    description = "Matrix-Telegram hybrid puppeting/relaybot bridge";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      bartoostveen
      eymeric
      nyanloutre
      nickcao
    ];
    mainProgram = "mautrix-telegram";
  };
})
