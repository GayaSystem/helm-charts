#!/usr/bin/bash

APP=$1

echo "** Update dependency for application-tmpl"
helm dependency update charts/application-tmpl || exit 1

echo "** Build dependency for application-tmpl"
helm dependency build charts/application-tmpl || exit 1

echo "** Update dependency for the application"
helm dependency update "charts/${APP}" || exit 1

echo "** Build dependency for the application"
helm dependency build "charts/${APP}" || exit 1

echo "** Dry-run install the application"
helm install mydemo "charts/${APP}/" --namespace="${APP}-dev" --debug --dry-run=client || exit 1
