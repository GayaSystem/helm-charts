RELEASE_NAME ?= my-app
CHART_PATH   ?= ./charts/$(RELEASE_NAME)
NAMESPACE    ?= default
ENV          ?= dev
VALUES_FILE  ?= values-$(ENV).yaml

.PHONY: help lint template diff deploy uninstall package deps

help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

deps:
	helm dependency update $(CHART_PATH)

lint:
	helm lint $(CHART_PATH) -f $(CHART_PATH)/$(VALUES_FILE)

template:
	helm template $(RELEASE_NAME) $(CHART_PATH) \
		--namespace $(NAMESPACE) \
		-f $(CHART_PATH)/$(VALUES_FILE)

diff:
	helm diff upgrade --install $(RELEASE_NAME) $(CHART_PATH) \
		--namespace $(NAMESPACE) \
		-f $(CHART_PATH)/$(VALUES_FILE)

deploy: deps
	helm upgrade --install $(RELEASE_NAME) $(CHART_PATH) \
		--namespace $(NAMESPACE) \
		--create-namespace \
		-f $(CHART_PATH)/$(VALUES_FILE) \
		--wait

uninstall:
	helm uninstall $(RELEASE_NAME) --namespace $(NAMESPACE)

package: deps
	helm package $(CHART_PATH) -d ./dist

clean:
	rm -rf ./dist