<div align="center">

# kubelogin

**A Kubernetes credential (exec) plugin implementing Microsoft Entra ID (Azure AD) authentication.**

![GitHub Release](https://img.shields.io/github/v/release/Azure/kubelogin?display_name=tag)
![GitHub License](https://img.shields.io/github/license/Azure/kubelogin)

</div>

## About

kubelogin is Microsoft's client-go credential plugin for clusters that
authenticate users with Microsoft Entra ID (formerly Azure AD), most often
Azure Kubernetes Service (AKS) with Entra ID integration. It is not
int128/kubelogin (`kubectl oidc-login`), a different tool with a similar name.

`kubelogin convert-kubeconfig -l <mode>` rewrites the users in your
kubeconfig to call the plugin, and from then on kubectl runs
`kubelogin get-token` whenever it needs a token. Supported login modes:
`devicecode`, `interactive` (browser), `spn` (service principal with a
secret or certificate), `ropc`, `msi` (managed identity), `workloadidentity`,
`azurecli`, `azd` and `azurepipelines`. Tokens are cached under
`~/.kube/cache/kubelogin/`; `kubelogin remove-cache-dir` clears them.

kubelogin needs kubectl (or another client-go program) to be useful. kubectl
is only suggested: Debian 13 (trixie) and newer ship it as the `kubectl`
package; on older Debian releases and on Ubuntu, install it from the
Kubernetes project's own apt repository. The `azurecli` mode also needs the
Azure CLI (`az`).

Bash, zsh and fish completions are included.

**[Read the documentation](https://azure.github.io/kubelogin/)**
