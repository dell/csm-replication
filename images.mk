# Copyright © 2026 Dell Inc. or its subsidiaries. All Rights Reserved.
#
# Dell Technologies, Dell and other trademarks are trademarks of Dell Inc.
# or its subsidiaries. Other trademarks may be trademarks of their respective 
# owners.

include overrides.mk
include helper.mk
YQ ?= yq

# Image metadata is sourced from the monorepo release configuration.
RELEASE_CONFIG ?= ../../.github/configs/release-config.yaml
IMAGE_RELEASE ?= $(shell $(YQ) -r '.version // ""' "$(RELEASE_CONFIG)" 2>/dev/null | sed 's/^v//')
CONTROLLER_REPLICATOR_VERSION ?= $(shell $(YQ) -r '.phases[].components[] | select(.name == "csm-replication") | .version // ""' "$(RELEASE_CONFIG)" 2>/dev/null | sed 's/^v//')
MIGRATOR_VERSION ?= $(shell $(YQ) -r '.images["dell-csi-migrator"].version // ""' "$(RELEASE_CONFIG)" 2>/dev/null | sed 's/^v//')
RESCANNER_VERSION ?= $(shell $(YQ) -r '.images["dell-csi-node-rescanner"].version // ""' "$(RELEASE_CONFIG)" 2>/dev/null | sed 's/^v//')
CONTROLLER_REPLICATOR_VERSION_ARG := $(patsubst v%,%,$(CONTROLLER_REPLICATOR_VERSION))
MIGRATOR_VERSION_ARG := $(patsubst v%,%,$(MIGRATOR_VERSION))
RESCANNER_VERSION_ARG := $(patsubst v%,%,$(RESCANNER_VERSION))
IMAGE_RELEASE_ARG := $(patsubst v%,%,$(IMAGE_RELEASE))
IMAGE_METADATA_REQUIRED := $(CONTROLLER_REPLICATOR_VERSION_ARG) $(MIGRATOR_VERSION_ARG) $(RESCANNER_VERSION_ARG) $(IMAGE_RELEASE_ARG)
-include ../csm/config/image-metadata.mk



CONTROLLER_IMAGE_NAME=dell-replication-controller
REPLICATOR_IMAGE_NAME=dell-csi-replicator
MIGRATOR_IMAGE_NAME=dell-csi-migrator
RESCANNER_IMAGE_NAME=dell-csi-node-rescanner
.PHONY: eval

eval:
	$(eval include csm-common.mk)
	$(eval include semver.mk)

image-build-controller: gen-semver vendor copy-csm-common eval
	$(BUILDER) build --pull -t "$(IMAGE_REGISTRY)/$(CONTROLLER_IMAGE_NAME):$(IMAGE_TAG)" --target controller --build-arg BASEIMAGE=$(CSM_BASEIMAGE) --build-arg GOIMAGE=$(DEFAULT_GOIMAGE) --build-arg IMAGE=$(CONTROLLER_IMAGE_NAME) --build-arg VERSION=$(CONTROLLER_REPLICATOR_VERSION_ARG) --build-arg RELEASE=$(IMAGE_RELEASE_ARG) .

image-push-controller:
	$(BUILDER) push "$(IMAGE_REGISTRY)/$(CONTROLLER_IMAGE_NAME):$(IMAGE_TAG)"

image-build-replicator: gen-semver vendor copy-csm-common eval
	$(eval include csm-common.mk)
	$(BUILDER) build --pull -t "$(IMAGE_REGISTRY)/$(REPLICATOR_IMAGE_NAME):$(IMAGE_TAG)" --target replicator --build-arg BASEIMAGE=$(CSM_BASEIMAGE) --build-arg GOIMAGE=$(DEFAULT_GOIMAGE) --build-arg IMAGE=$(REPLICATOR_IMAGE_NAME) --build-arg VERSION=$(CONTROLLER_REPLICATOR_VERSION_ARG) --build-arg RELEASE=$(IMAGE_RELEASE_ARG) .

image-push-replicator:
	$(BUILDER) push "$(IMAGE_REGISTRY)/$(REPLICATOR_IMAGE_NAME):$(IMAGE_TAG)"

image-build-migrator: gen-semver vendor copy-csm-common eval
	$(eval include csm-common.mk)
	$(BUILDER) build --pull -t "$(IMAGE_REGISTRY)/$(MIGRATOR_IMAGE_NAME):$(IMAGE_TAG)" --target migrator --build-arg BASEIMAGE=$(CSM_BASEIMAGE) --build-arg GOIMAGE=$(DEFAULT_GOIMAGE) --build-arg IMAGE=$(MIGRATOR_IMAGE_NAME) --build-arg VERSION=$(MIGRATOR_VERSION_ARG) --build-arg RELEASE=$(IMAGE_RELEASE_ARG) .

image-push-migrator:
	$(BUILDER) push "$(IMAGE_REGISTRY)/$(MIGRATOR_IMAGE_NAME):$(IMAGE_TAG)"

image-build-rescanner: gen-semver vendor copy-csm-common eval
	$(eval include csm-common.mk)
	$(BUILDER) build --pull -t "$(IMAGE_REGISTRY)/$(RESCANNER_IMAGE_NAME):$(IMAGE_TAG)" --target rescanner --build-arg BASEIMAGE=$(CSM_BASEIMAGE) --build-arg GOIMAGE=$(DEFAULT_GOIMAGE) --build-arg IMAGE=$(RESCANNER_IMAGE_NAME) --build-arg VERSION=$(RESCANNER_VERSION_ARG) --build-arg RELEASE=$(IMAGE_RELEASE_ARG) .

image-push-rescanner:
	$(BUILDER) push "$(IMAGE_REGISTRY)/$(RESCANNER_IMAGE_NAME):$(IMAGE_TAG)"

images: image-build-controller image-build-replicator image-build-migrator image-build-rescanner
push: image-push-controller image-push-replicator image-push-migrator image-push-rescanner
