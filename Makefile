

PLUGIN_NAME     := $(shell sed -n 's,.*<plugin.*name="\([^"]*\)".*,\1,p' misc/repo.xml)

# We use a git tag to define the version of the plugin we are building.
# Usually this is of the form x.y.z, but if we're building for dev testing
# and we have some commits after the most recent x.y.z tag, then git describe
# will append additional information, e.g. "0.4.2-4-g5a21db7".
# However, the LMS plugin version comparator doesn't grok the "-4-g5a21db7"
# the way we want it to and it sees this dev build as less than the base
# 0.4.2 version.
# So, we transform it to something like "0.4.2+4g5a21db7", which seems to
# cause LMS to see this build as newer than 0.4.2.
# This is definitely an abuse of the current implementation of the version
# comparator, but we only depend on it for dev testing builds.
# PLUGIN_VERSION is normally derived from `git describe`, but allow the caller
# to override on the command line (the CI release workflow does this with the
# pushed tag) so we don't depend on any annotated-tag reachability quirks of
# shallow clones / detached-HEAD checkouts.
PLUGIN_VERSION ?= $(shell git describe 2>/dev/null | sed -E 's/^v?([0-9]+\.[0-9]+\.[0-9]+)-([0-9]+)-(g[0-9a-f]+)$$/\1+\2\3/' | sed -E 's/^v//')

# GNU and BSD `date` disagree on how to format an epoch; try GNU first
# (`-d @ts`), fall back to BSD (`-r ts`).
GIT_COMMIT_TS   := $(shell git log -1 --format="%at")
GIT_COMMIT_DATE := $(shell env TZ= date -d @$(GIT_COMMIT_TS) '+%Y-%m-%dT%H:%M:%S' 2>/dev/null || env TZ= date -r $(GIT_COMMIT_TS) '+%Y-%m-%dT%H:%M:%S')
PLUGIN_ZIP       = lms-plugin-$(PLUGIN_NAME)-$(PLUGIN_VERSION).zip
PLUGIN_ZIPURL    = https://github.com/InnovoDeveloper/lms-plugin-pandora/releases/download/$(PLUGIN_VERSION)/$(PLUGIN_ZIP)

OBJDIR = obj

ZIPEXTRAS += README.md
ZIPEXTRAS += LICENSE
ZIPEXTRAS += 3RDPARTY.md


.PHONY: dist
dist:
	rm -Rf $(OBJDIR)
	mkdir -p $(OBJDIR)
	# seed the plugin dir
	tar cf - plugin | (cd $(OBJDIR) && tar xf -)
	cp $(ZIPEXTRAS) $(OBJDIR)/plugin/
	# update install.xml with our version
	m4 -D__VERSION__=$(PLUGIN_VERSION) plugin/install.xml \
	  > $(OBJDIR)/plugin/install.xml
	# set all file times to the git commit date
	find $(OBJDIR)/plugin -type f | while read f; do \
	  env TZ= touch -d $(GIT_COMMIT_DATE) "$$f" ;    \
	  done
	# zip it up
	(cd $(OBJDIR)/plugin && find . -type f | sort \
	  | zip -X --names-stdin ../plugin.zip)
	# create the distribution
	mkdir -p $(OBJDIR)/dist
	cp $(OBJDIR)/plugin.zip $(OBJDIR)/dist/$(PLUGIN_ZIP)
	m4 -D__VERSION__=$(PLUGIN_VERSION)                                \
	   -D__ZIPURL__=$(PLUGIN_ZIPURL)                                  \
	   -D__SHA__=`shasum $(OBJDIR)/dist/$(PLUGIN_ZIP) | cut -d\  -f1` \
	   misc/repo.xml > $(OBJDIR)/dist/repo.xml


.PHONY: clean
clean:
	rm -Rf $(OBJDIR)

