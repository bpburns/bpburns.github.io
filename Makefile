.PHONY: help serve build post deploy inspect-rss clean

# GitHub Pages serves this user site from the root of PAGES_BRANCH. The site
# source lives on the `src` branch.
REMOTE ?= origin
PAGES_BRANCH ?= main

help: ## Makefile help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

serve: ## Serve the site locally, including drafts
	hugo server --buildDrafts

build: ## Build the site into public/
	hugo --gc --minify --cleanDestinationDir

post: ## Create a draft post: make post NAME=12-my-post
	@test -n "$(NAME)" || { echo "usage: make post NAME=12-my-post"; exit 1; }
	hugo new content blog/posts/$(NAME).md

deploy: build ## Commit public/ onto the Pages branch and push it
	git fetch $(REMOTE) $(PAGES_BRANCH)
	@set -e; \
	export GIT_INDEX_FILE="$$(mktemp -u)"; \
	trap 'rm -f "$$GIT_INDEX_FILE"' EXIT; \
	git --work-tree=public add --all; \
	tree=$$(git write-tree); \
	commit=$$(git commit-tree $$tree -p FETCH_HEAD -m "Deployed $$(git describe --always --dirty) with Hugo $$(hugo version | awk '{print $$2}')"); \
	git push $(REMOTE) $$commit:refs/heads/$(PAGES_BRANCH)

inspect-rss: ## Get a copy of the live RSS XML
	curl https://bpburns.github.io/feed_rss_created.xml | xmllint --format - | less

clean: ## Remove all build artifacts and caches.
	rm -rf public/ resources/ .hugo_build.lock
