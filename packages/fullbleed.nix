{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook4,
  at-spi2-core,
  curl,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gnome,
  gsettings-desktop-schemas,
  gtk4,
  harfbuzz,
  librsvg,
  libxcb,
  libxkbcommon,
  python3Packages,
  vulkan-loader,
  wayland,
  webp-pixbuf-loader,
  xz,
  zenity,
  inputMethodLibs ? [ ],
}:

stdenv.mkDerivation rec {
  pname = "fullbleed";
  version = "0.5.0-beta.3";

  src = fetchurl {
    url = "https://github.com/afomera/${pname}/releases/download/v${version}/FullBleed-${version}-${stdenv.hostPlatform.parsed.kernel.name}-${stdenv.hostPlatform.linuxArch}.tar.gz";
    hash = "sha256-ENct0GMUlUG07wTB7y2bx5S5Xyuk+JnssNFNNMRUMW0=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook4
  ];

  buildInputs = [
    at-spi2-core
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    gtk4
    harfbuzz
    libxcb
    libxkbcommon
    stdenv.cc.cc.lib
    wayland
    xz
  ];

  appendRunpaths = [
    (lib.makeLibraryPath (
      [
        curl
        gtk4
        vulkan-loader
        wayland
      ]
      ++ inputMethodLibs
    ))
  ];

  postPatch = ''
    patchInsn() {
      local found
      found=$(od -An -v -tx4 --endian=little -j "$(($1))" -N 4 bin/fullbleed | tr -d ' ')
      if [ "$found" != "$2" ]; then
        echo "hideTitleBar: expected $2 at $1, found $found" >&2
        exit 1
      fi
      printf "\\x''${3:6:2}\\x''${3:4:2}\\x''${3:2:2}\\x''${3:0:2}" \
        | dd of=bin/fullbleed bs=1 seek="$(($1))" conv=notrunc status=none
    }

    patchInsn 0x1289ec 528004c1 52800141
    patchInsn 0x1289f0 52800d42 52800002
    patchInsn 0x128a00 52a84308 52800008
    patchInsn 0x128a0c f9000260 f900027f
    patchInsn 0x2e7fe4 1a941695 2a1403f5
  '';

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/fullbleed -t $out/bin
    install -Dm755 lib/fullbleed/libwgpu_native.so -t $out/lib/fullbleed
    cp -r share $out/share

    runHook postInstall
  '';

  postInstall = ''
    export GDK_PIXBUF_MODULE_FILE="${
      gnome._gdkPixbufCacheBuilder_DO_NOT_USE {
        extraLoaders = [
          librsvg
          webp-pixbuf-loader
        ];
      }
    }"
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --suffix PATH : ${
        lib.makeBinPath [
          glib
          python3Packages.weasyprint
          zenity
        ]
      }
    )
  '';

  meta = {
    description = "Markdown editor with source, visual and preview modes";
    homepage = "https://fullbleed.app";
    downloadPage = "https://github.com/afomera/${pname}/releases";
    changelog = "https://github.com/afomera/${pname}/releases/tag/v${version}";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = pname;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
}
