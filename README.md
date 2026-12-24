![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/kubelogin-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/kubelogin-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/kubelogin-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/kubelogin-debian)

<h1>
   <p align="center">
     <a href="https://azure.github.io/kubelogin/"><img src="https://github.com/dariogriffo/kubelogin-debian/blob/main/kubelogin-logo.svg" alt="kubelogin Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/kubelogin-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>kubelogin for Debian
   </p>
</h1>
<p align="center">
 kubelogin is Microsoft's Kubernetes credential plugin for Microsoft Entra ID (Azure AD): it lets kubectl sign in to AKS and other Entra ID clusters.
</p>

# kubelogin for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [Azure kubelogin](https://github.com/Azure/kubelogin/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- armhf (ARMv7) - All distributions (built from upstream's `linux-armv7` binary)

These are the Linux architectures upstream publishes. There are no i386,
armel, ppc64el, s390x or riscv64 packages.

> ℹ️ This is **Azure/kubelogin** (command `kubelogin`), not
> [int128/kubelogin](https://github.com/int128/kubelogin), the OIDC plugin
> that installs as `kubectl oidc-login` and which Homebrew's core
> `kubelogin` formula builds. Bash, zsh and fish completions are generated
> from the binary (`kubelogin completion <shell>`) and included.

kubelogin is a statically linked Go binary. Its only dependency is
`ca-certificates`, for TLS connections to Microsoft Entra ID.

**It needs kubectl.** kubelogin is a client-go exec plugin: kubectl (or any
other client-go program) runs `kubelogin get-token` to fetch a token, after
`kubelogin convert-kubeconfig` has pointed your kubeconfig at it. kubectl is
only a `Suggests`, because it isn't in every suite: Debian 13 (trixie) and
newer ship it as `kubectl`; on Bookworm and on Ubuntu, install it from the
[Kubernetes apt repository](https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/).
The `azurecli` login mode also needs the Azure CLI (`az`, suggested as
`azure-cli`). kubelogin has no self-updater: updates come through apt.

```sh
az aks get-credentials --resource-group <rg> --name <cluster>
kubelogin convert-kubeconfig -l azurecli
kubectl get nodes
```

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the kubelogin source code, see
[Azure/kubelogin](https://github.com/Azure/kubelogin/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-kubelogin-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-kubelogin-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/kubelogin-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y kubelogin
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/kubelogin-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <kubelogin_version> <build_version> <architecture>
# Example: ./build.sh 0.2.23 1 arm64
```

### Build for all architectures
```sh
./build.sh <kubelogin_version> <build_version> all
# Example: ./build.sh 0.2.23 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf)

## Disclaimer

- This repo is not open for issues related to kubelogin. This repo is only for _unofficial_ Debian packaging.
