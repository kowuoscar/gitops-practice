multipass launch 24.04 --name argo-lab --cpus 2 --memory 4G --disk 15G
multipass exec argo-lab -- bash -c 'curl -sfL https://get.k3s.io | INSTALL_K3S_VERSION="v1.37.3+k3s1" sh -'

IP=$(multipass info argo-lab --format csv | tail -1 | cut -d, -f3)
multipass exec argo-lab -- sudo cat /etc/rancher/k3s/k3s.yaml | sed "s/127.0.0.1/$IP/" > ~/.kube/argo-lab.yaml
chmod 600 ~/.kube/argo-lab.yaml
export KUBECONFIG=~/.kube/argo-lab.yaml   # dans chaque terminal

kubectl create namespace argocd
kubectl apply -n argocd --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.4/manifests/install.yaml
kubectl config set-context --current --namespace=argocd
kubectl wait --for=condition=Available deploy --all --timeout=300s
argocd login --core