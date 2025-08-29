# luarocks-module-headers.mk

Makefile library that auto-detects LuaRocks C/C++ module headers and adds them to CPPFLAGS.

## Overview

This Makefile library provides the `LRH_CREATE_LINKS` macro that automatically finds header files (`.h`, `.hpp`, `.hxx`, `.hh`) in LuaRocks modules' `conf/` directories and creates symbolic links in the `build/include/` directory. When this library is included, it automatically adds `-Ibuild/include/` to `CPPFLAGS`.

## Features

- **Automatic Header Discovery**: Searches for C/C++ header files (`.h`, `.hpp`, `.hxx`, `.hh`) in the `conf/` directories of LuaRocks modules
- **Symbolic Link Creation**: Creates organized symbolic links in `build/include/` directory
- **Module Filtering**: Optionally limit header discovery to specific modules using `LRH_INCLUDES`
- **Automatic CPPFLAGS Update**: Automatically adds `-Ibuild/include/` to compilation flags

## Installation

1. Copy `luarocks-module-headers.mk` to your project's `mk/` directory:
   ```bash
   cp luarocks-module-headers.mk mk/
   ```

2. Include the library in your `Makefile`:
   ```makefile
   include mk/luarocks-module-headers.mk
   ```

## Usage

### Basic Usage

Include the library and call the `LRH_CREATE_LINKS` macro in your Makefile:

```makefile
include mk/luarocks-module-headers.mk

# Create symbolic links for all available module headers
your-target:
	$(LRH_CREATE_LINKS)
	# Your build commands here
```

### Limiting to Specific Modules

To limit header discovery to specific modules, define the `LRH_INCLUDES` variable:

```makefile
# In your Makefile
LRH_INCLUDES = module1 module2
include mk/luarocks-module-headers.mk

your-target:
	$(LRH_CREATE_LINKS)
	# Your build commands here
```

You can also define `LRH_INCLUDES` in your rockspec's `build.variables`:

```lua
-- In your rockspec
build = {
   type = "make",
   variables = {
      LRH_INCLUDES = "module1 module2"
   }
}
```

## Configuration

### Variables

- `LRH_INCLUDES`: Space-separated list of module names to include (optional)
- `LRH_BUILD_DIR`: Directory for symbolic links (default: `build/include`)
- `LIBDIR`: LuaRocks library directory (automatically provided by LuaRocks)

### Directory Structure

The library expects the standard LuaRocks directory structure:
```
/path/to/rocks/
├── MODULE_NAME/
│   └── VERSION/
│       ├── lib/          # Libraries
│       └── conf/         # Header files (searched by this library)
│           ├── *.h       # C header files to be linked
│           ├── *.hpp     # C++ header files to be linked
│           ├── *.hxx     # C++ header files to be linked
│           └── *.hh      # C++ header files to be linked
```

Created symbolic links will be organized as:
```
build/include/
├── MODULE_NAME/
│   └── header_file.h -> /path/to/rocks/MODULE_NAME/VERSION/conf/header_file.h
```

## How It Works

1. **Module Discovery**: Extracts the current module name from the `LIBDIR` path
2. **Header Search**: Finds all C/C++ header files (`.h`, `.hpp`, `.hxx`, `.hh`) in `conf/` directories within the LuaRocks tree
3. **Link Creation**: Creates symbolic links in `build/include/MODULE_NAME/` structure
4. **CPPFLAGS Update**: Automatically adds `-Ibuild/include/` to compilation flags

## Installing Headers to conf/ Directory

If you're developing a LuaRocks module that provides header files, you should install them to the `conf/` directory using LuaRocks' `CONFDIR` variable.

### In rockspec with copy-based install

```lua
-- In your rockspec
build = {
   type = "builtin",
   install = {
      copy = {
         ["your-header.h"] = "$(CONFDIR)/your-header.h",
         ["subdir/another.hpp"] = "$(CONFDIR)/subdir/another.hpp"
      }
   }
}
```

### In Makefile-based build

```makefile
# In your Makefile
install-headers:
	mkdir -p $(CONFDIR)
	cp your-header.h $(CONFDIR)/
	cp -r include/ $(CONFDIR)/

# In your rockspec
build = {
   type = "make",
   install = {
      copy = {}  -- Let make handle header installation
   },
   build_target = "all install-headers"
}
```

## Requirements

- GNU Make
- POSIX-compliant shell
- LuaRocks environment (provides `LIBDIR` variable)

## License

MIT License. See the source file for full license text.
