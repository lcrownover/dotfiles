# zsh-specific
kube_reload() {
  local files=(~/.kube/config(N) ~/.kube/configs/*.(yaml|yml)(N))
  export KUBECONFIG=${(j.:.)files}
}
kube_reload

if command -v kubectl >/dev/null 2>&1; then
    kubectl() {
        unfunction kubectl
        source <(command kubectl completion zsh)
        kubectl "$@"
    }
    alias k=kubectl
fi
