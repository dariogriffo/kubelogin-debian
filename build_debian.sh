KUBELOGIN_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$KUBELOGIN_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <kubelogin_version> <build_version> [architecture]"
    echo "Example: $0 0.2.23 1 arm64"
    echo "Example: $0 0.2.23 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, armhf, all"
    exit 1
fi

# Upstream tags carry a "v" prefix (e.g. v0.2.23); the asset names carry no
# version at all.
UPSTREAM_URL="https://github.com/Azure/kubelogin/releases/download/v${KUBELOGIN_VERSION}"

# Map a Debian architecture to upstream's asset spelling. All three Linux
# binaries are statically linked Go binaries (CGO_ENABLED=0), so they run on
# every suite we target and need no library dependencies. Upstream's "armv7"
# build is what armhf is.
get_kubelogin_release() {
    local arch=$1
    case "$arch" in
        "amd64") echo "kubelogin-linux-amd64" ;;
        "arm64") echo "kubelogin-linux-arm64" ;;
        "armhf") echo "kubelogin-linux-armv7" ;;
        *)       echo "" ;;
    esac
}

# The zip holds a single binary at bin/linux_<arch>/kubelogin. It is
# extracted and the binary moved to <release>/kubelogin. The download is
# checked against upstream's per-asset .sha256 file.
download_release() {
    local release=$1
    local inner

    rm -rf "$release" || true
    rm -f "${release}.zip" "${release}.zip.sha256" || true

    if ! wget -q "${UPSTREAM_URL}/${release}.zip"; then
        echo "❌ Failed to download ${release}.zip"
        return 1
    fi

    if ! wget -q "${UPSTREAM_URL}/${release}.zip.sha256" \
        || ! grep -E "^[0-9a-f]{64}  ${release}\.zip\$" "${release}.zip.sha256" | sha256sum -c --quiet -; then
        echo "❌ Checksum verification failed for ${release}.zip"
        rm -f "${release}.zip.sha256"
        return 1
    fi
    rm -f "${release}.zip.sha256"

    inner="bin/${release#kubelogin-}"
    inner="${inner/-/_}/kubelogin"
    mkdir -p "$release"
    if ! unzip -q -j "${release}.zip" "$inner" -d "$release"; then
        echo "❌ Failed to extract $inner from ${release}.zip"
        return 1
    fi
    rm -f "${release}.zip"

    if [ ! -f "$release/kubelogin" ]; then
        echo "❌ Unexpected zip layout for $release (missing kubelogin binary)"
        return 1
    fi
    chmod +x "$release/kubelogin"
}

# Shell completions come from running kubelogin, and they are the same for
# every architecture, so they are generated once with the binary that runs on
# this machine (the arm binaries can't run in the amd64 build image).
generate_completions() {
    local native_arch native_release

    case "$(uname -m)" in
        x86_64)        native_arch=amd64 ;;
        aarch64|arm64) native_arch=arm64 ;;
        armv7l)        native_arch=armhf ;;
        *) echo "❌ No kubelogin binary runs on $(uname -m) to generate completions"; return 1 ;;
    esac
    native_release=$(get_kubelogin_release "$native_arch")

    if ! download_release "$native_release"; then
        echo "❌ Failed to download kubelogin to generate completions"
        return 1
    fi

    rm -rf completions
    if ! sh debian/gen-completions.sh "$native_release/kubelogin" completions; then
        echo "❌ Failed to generate shell completions"
        return 1
    fi
    rm -rf "$native_release"
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local kubelogin_release

    kubelogin_release=$(get_kubelogin_release "$build_arch")
    if [ -z "$kubelogin_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $kubelogin_release"

    if ! download_release "$kubelogin_release"; then
        echo "❌ Failed to prepare kubelogin binary for $build_arch"
        return 1
    fi

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$KUBELOGIN_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "kubelogin-$build_arch" \
        --build-arg KUBELOGIN_VERSION="$KUBELOGIN_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg KUBELOGIN_RELEASE="$kubelogin_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "kubelogin-$build_arch")"
    if ! docker cp "$id:/kubelogin_$FULL_VERSION.deb" - > "./kubelogin_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./kubelogin_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$kubelogin_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

if ! generate_completions; then
    exit 1
fi

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building kubelogin $KUBELOGIN_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures
    ARCHITECTURES=("amd64" "arm64" "armhf")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la kubelogin_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi

rm -rf completions
