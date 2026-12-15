#!/usr/bin/env bash

echo "# Build application-tmpl package from main branch"
make RELEASE_NAME=application-tmpl package

echo
echo "# Build packages from main branch"
APPS=$(find charts/* -type d -maxdepth 0)
for APP in ${APPS}; do
  APP=${APP#*/}
  if [ "${APP}" != "application-tmpl" ]; then
    echo "## Build ${APP} package"
    make RELEASE_NAME="${APP}" ENV=prod package
  fi
  echo
done

echo "# Build packages from tags"
TAGS=$(git tag | grep -E -e "-[0-9]+\.[0-9]+\.[0-9]+")
for TAG in ${TAGS}; do
  APP=${TAG%-*}
  echo
  echo "## Build ${TAG} package"
  git switch -q --detach "${TAG}"
  make RELEASE_NAME="${APP}" ENV=prod package
done

cd dist/ || exit 1
helm repo index .
cd ..

#mkdir -p packages
#mv dist packages/helm-charts