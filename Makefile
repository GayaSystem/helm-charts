RELEASE_NAME ?= my-app
CHART_PATH   ?= ./charts/$(RELEASE_NAME)
NAMESPACE    ?= $(RELEASE_NAME)
VALUES_FILE  ?= values.yaml
ENV          ?= prod
HOST_PATH    ?= /

.PHONY: help lint template diff deploy uninstall package deps

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

deps: ## Update chart dependencies
	helm dependency update $(CHART_PATH)

lint: ## Lint the Helm chart
	helm lint $(CHART_PATH) -f $(CHART_PATH)/$(VALUES_FILE)

template: ## Render Kubernetes manifests locally
	helm template $(RELEASE_NAME) $(CHART_PATH) \
		--namespace $(NAMESPACE) \
		-f $(CHART_PATH)/$(VALUES_FILE)

diff: ## Preview changes before deploying (requires helm-diff plugin)
	helm diff upgrade --install $(RELEASE_NAME) $(CHART_PATH) \
		--namespace $(NAMESPACE) \
		-f $(CHART_PATH)/$(VALUES_FILE)

deploy: deps ## Install or upgrade the Helm release
	helm upgrade \
	  --install ${RELEASE_NAME} \
	  ${CHART_PATH} \
	  --namespace ${NAMESPACE} \
	  --create-namespace \
	  --set environment=${ENV} \
	  --set host.path=$HOST_PATH

uninstall: ## Remove the Helm release
	helm uninstall $(RELEASE_NAME) --namespace $(NAMESPACE)
	kubectl delete namespace ${NAMESPACE}

package: deps
	helm package $(CHART_PATH) -d ./dist

port-forward: ## Start Traefik port-forwarding to port 8080
	kubectl port-forward svc/reverse-proxy-traefik 8080:80 -n traefik

clean:
	rm -rf ./dist