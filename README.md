# Helm Charts

La documentation générique se trouve dans [le wiki](https://github.com/GayaSystem/Documentation/wiki/%5BR&D%5D-Cloud).
Ici se trouve la documentation spécifique au projet helm-charts.

## Liens utiles

* [Provision a free personal Helm chart repo using GitHub](https://gerkelznik.github.io/provision-personal-helm-chart-repo/)

## Installation d'une nouvelle application

### Créer les fichiers de la nouvelle application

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

> [!CAUTION]
> Remplacer par l'utilisation d'une action dans le projet `gitops-infra`

## Déploiement

### Préparer Docker

> [!IMPORTANT]
> À faire une fois !

1. Installer Docker Client
2. S'identifier sur GitHub avec un token qui a accès en lecture à `ghcr.io`

```
read GH_USER
read -s GH_TOKEN
export GH_USER GH_TOKEN
echo $GH_TOKEN | docker login --password-stdin -u $GH_USER ghcr.io
```

3. Installer `gateway-api`

```
kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.1/standard-install.yaml
```

4. [Installer Traefik](https://github.com/GayaSystem/Documentation/wiki/Installer-Traefik-sur-k8s)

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
export GH_USER GH_TOKEN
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
export PROJECT
export env=dev
export ns=${PROJECT}-${env}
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

2. Mettre à jour les dépendances.

```
helm dependency update ./charts/${PROJECT}
```

3. Déployer l'application sur Docker.

```
helm upgrade \
  --install ${PROJECT} \
  ./charts/${PROJECT} \
  --namespace ${ns} \
  --create-namespace \
  --set env=${env} \
  --set ingress.path=/${PROJECT}
```
