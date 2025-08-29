#
# luarocks-module-headers.mk
# auto-detects LuaRocks C/C++ module headers and adds them to CPPFLAGS.
#
# Copyright (c) 2025 Masatoshi Fukunaga
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#
# Define the following variables before including this file:
# - LIBDIR: LuaRocks library directory (provided by LuaRocks)
# - LRH_INCLUDES: List of dependent module names (e.g., module1 module2) [optional]
ifndef LIBDIR
$(error LIBDIR must be defined before including luarocks-module-headers.mk. This is usually provided by LuaRocks)
endif

# Extract module name from LIBDIR path
# LIBDIR format: /path/to/rocks/MODULE_NAME/VERSION/lib
LRH_MODULE_NAME=$(shell basename "$$(dirname "$$(dirname "$(LIBDIR)")")")

ifndef LRH_INCLUDES
LRH_INCLUDES=
endif

# Configuration - use LRH_ prefix to avoid conflicts
LRH_BUILD_DIR?=build/include
LRH_LINKS_MARKER=$(LRH_BUILD_DIR)/.links_created
# Prepend to CPPFLAGS to ensure our include path takes precedence
override CPPFLAGS:=$(CPPFLAGS) -I$(LRH_BUILD_DIR)

# Extract base rocks directory from LIBDIR
# LIBDIR format: /path/to/rocks/MODULE_NAME/VERSION/lib
# LRH_ROCKSDIR: /path/to/rocks
LRH_ROCKSDIR=$(shell dirname "$$(dirname "$$(dirname "$(LIBDIR)")")")

# Determine search scope based on LRH_INCLUDES
ifdef LRH_INCLUDES
# Search only in specified modules
LRH_FIND_PATHS=$(foreach mod,$(LRH_INCLUDES),$(LRH_ROCKSDIR)/$(mod))
else
# Search all modules
LRH_FIND_PATHS=$(LRH_ROCKSDIR)
endif

# Macro to create header links
define LRH_CREATE_LINKS
	@mkdir -p $(LRH_BUILD_DIR)
	@echo "Creating header symlinks in $(LRH_BUILD_DIR)"
	@if [ -n "$(LRH_INCLUDES)" ]; then \
		echo "  Limiting search to modules: $(LRH_INCLUDES)"; \
	else \
		echo "  Searching all available modules"; \
	fi
	@# Find all headers and filter for conf/ directories
	@find $(LRH_FIND_PATHS) \( -name "*.h" -o -name "*.hpp" -o -name "*.hxx" -o -name "*.hh" \) -type f 2>/dev/null | while read header; do \
		rel_path=$${header#$(LRH_ROCKSDIR)/}; \
		module=$${rel_path%%/*}; \
		rest_path=$${rel_path#*/}; \
		version=$${rest_path%%/*}; \
		after_version=$${rest_path#*/}; \
		if [ "$${after_version%%/*}" = "conf" ]; then \
			conf_path="$(LRH_ROCKSDIR)/$$module/$$version/conf"; \
			header_rel_path=$${header#$$conf_path/}; \
			target_path="$(LRH_BUILD_DIR)/$$module/$$header_rel_path"; \
			target_dir=$$(dirname "$$target_path"); \
			mkdir -p "$$target_dir"; \
			ln -sf "$$header" "$$target_path"; \
			echo "  Linked: $$module/$$header_rel_path"; \
		else \
			echo "  Skipped: $$rel_path (not in conf/ directory)"; \
		fi; \
	done
	@touch $(LRH_LINKS_MARKER)
endef

