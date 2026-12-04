# Helm Charts

## Liens utiles

* https://gerkelznik.github.io/provision-personal-helm-chart-repo/

## Installation d'une nouvelle application

### Créer les fichiers de l'application

Exécuter les commandes suivantes en remplaçant `my-app` par le nom de l'application.

```
app=my-app
helm create ${app}
cd helm-charts/charts/${app}/templates
rm -rf tests
```

### Créer les fichiers des environnements de déploiement

Dans le dépôt `gitops-infra`. Exécuter les commandes suivantes en remplaçant `my-app` par le nom de l'application.

```
app=my-app
git clone git@github.com:GayaSystem/gitops-infra.git
cd gitops-infra/clusters/environments
mkdir -p dev/${app} staging/${app} prod/${app}
touch dev/${app}/values.yaml staging/${app}/values.yaml prod/${app}/values.yaml
```

## Déploiement

### Préparer Docker

> [!IMPORTANT]
> À faire une fois !

1. Installer Docker Client
2. S'identifier sur GitHub avec un token qui a accès en lecture à `ghcr.io`

```
GH_USER=...
read -s GH_TOKEN \
echo $GH_TOKEN | docker login --password-stdin -u $GH_USER ghcr.io
```

3. Installer Traefik

```
helm upgrade --install reverse-proxy traefik/traefik \
  --namespace traefik --create-namespace \
  --set ingressClass.enabled=true \
  --set ingressClass.isDefaultClass=false \
  --set ingressClass.name=reverse-proxy \
  --set providers.kubernetesIngress.ingressClass=reverse-proxy \
  --set providers.kubernetesCRD.ingressClass=reverse-proxy \
  --set service.type=LoadBalancer \
  --set ports.web.exposedPort=80 \
  --set ports.websecure.exposedPort=443
```

## Développement

> [!NOTE]
> Pour simplifier, ouvrir 2 terminaux :
> - Un pour compiler le code de l'application (${PROJECT})
> - Un pour déployer l'application (helm-charts/charts)

### Préparer l'environnement

Executer les commandes suivantes dans les 2 terminaux.

```
read GH_USER
read -s GH_TOKEN
```

### Construire l'image à tester (Terminal 1)

1. S'identifier sur Docker Hub

```
echo $GH_TOKEN | docker login --password-stdin -u $GH_USER dhi.io
```

2. Aller dans le projet source

```
cd [projet]
PROJECT=$(pwd|sed 's/.*\///')
```

3. Construire l'image

```
docker build . -t gayasystem/${PROJECT}:latest
```

### Déployer localement (Terminal 2)

1. Aller dans le dossier des charts Helm

```
cd helm-charts
```

2. Déployer l'application sur Docker.

```
helm upgrade \
  --install ${PROJECT} \
  ./charts/${PROJECT} \
  --namespace ${PROJECT} \
  --create-namespace \
  --values ./charts/${PROJECT}/values-dev.yaml \
  --set environment=development
```

3. Suppimer l'application.
```
helm uninstall ${PROJECT} -n ${PROJECT}
```