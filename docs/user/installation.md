# Installation

Linux (x86-64 and ARM64) is the primary platform for scientific modeling,
development, and high-performance computing (HPC). macOS and Windows are
also supported for ordinary non-MPI use. Install a binary package unless
you need to build or modify the native source.

## Conda-forge

Install in an activated Conda environment:

```bash
conda install -c conda-forge xstar-tools
```

The supported build platforms are:

| Operating system | Architecture | Native/PyPI qualification | Conda-forge target |
|---|---|---|---|
| Linux | x86-64 | Accepted | `linux-64` |
| Linux | ARM64 | Accepted | `linux-aarch64` |
| macOS | Intel | Accepted | `osx-64` |
| macOS | Apple Silicon | Accepted | `osx-arm64` |
| Windows | x86-64 | Accepted | `win-64` (CI accepted) |

Windows binary users do not need to install MinGW or MSYS2 separately.
Conda resolves CFITSIO and compiler-runtime dependencies. Check the
[conda-forge package files](https://anaconda.org/conda-forge/xstar-tools/files)
for published builds; the Windows CI matrix passed and feedstock PR #12
was merged. Platform qualification and publication are separate.
See {doc}`../developer/conda_packaging` for details.

## PyPI

Python 3.9 or newer is required. Install a published binary wheel with:

```bash
python -m pip install --only-binary=:all: xstar-tools
```

Ordinary release wheels include the native non-MPI runtime and repaired
dependencies; a separate compiler is not needed. The full release-wheel
matrix targets CPython 3.9–3.14; the five-platform installed-runtime closure
(0.6.91.4) qualified CPython 3.13, and Linux ARM64 was also qualified for
CPython 3.11. Check PyPI for published wheels matching your interpreter
and architecture. See {doc}`../developer/packaging` for the release policy.

Both binary distributions retain `zone-cpp`, the public C API,
`xstar-cpp` and XSTAR2XSPEC executables. They omit the optional standalone
Python-embedding plugin and MPI. The atomic database remains external.

## Verify the installation

From the activated environment (equally applicable to Linux, macOS and Windows):

```bash
xstar-tools version
xstar-tools backends
xstar-cpp --version
xstar-cpp --abi
xstar-xspec --version
xstar-tools doctor --require zone-cpp --json
```

## Native source builds

Build from source only when needed. Use a C++17 compiler, GNU Make,
CFITSIO development files, pkg-config, and Python development support
for the full native build. The native build policy is controlled by
`pyproject.toml` and the setuptools build hook. See
{doc}`../cpp/build` for build options and
{doc}`../developer/cross_platform_portability_status` for qualification scope.
The optional full-model ARM64 comparison remains `NOT_RUN`.

### Linux

Typical prerequisites are:

- a C++17 compiler;
- GNU Make;
- Python development support / `python3-config`;
- CFITSIO development headers/libraries;
- `pkg-config`.

On Debian/Ubuntu, CFITSIO development files are normally provided by `libcfitsio-dev`.

Build:

```bash
make -C src/xstar_tools/xstar/cpp -j4 PLATFORM=linux
```

### macOS

Install:

```bash
brew install cfitsio pkg-config
```

Build:

```bash
make -C src/xstar_tools/xstar/cpp -j4 PLATFORM=macos
```

The qualified macOS build uses Apple Clang, `.dylib` libraries, `@rpath` install names, and `@loader_path` sibling discovery.

For Windows-specific source compilation, see {doc}`../developer/windows_source_compilation`.

### Build the Python package from source

For a source checkout on Linux or another compatible POSIX environment:

```bash
python -m pip install .
```

To require native compilation, use `XSTAR_TOOLS_NATIVE=required python -m pip install .`.
To request a Python-only installation, use `XSTAR_TOOLS_NATIVE=off python -m pip install .`.
`XSTAR_TOOLS_NATIVE_JOBS=N` controls Make parallelism. See the developer
packaging guide for platform-specific build environments.

## Optional MPI build

MPI is not part of the normal build. On an MPI-capable Linux/HPC environment:

```bash
make -C src/xstar_tools/xstar/cpp mpi
```

or:

```bash
make -C src/xstar_tools/xstar/cpp xstar-xspec-mpi
```

The wrapper can be overridden with `MPICXX=/path/to/mpic++`.

## Editable development checkout

```bash
python -m pip install -e '.[dev]'
```

For documentation dependencies:

```bash
python -m pip install -e '.[docs]'
```

## Atomic data is separate

`atdb.fits` and `coheat.dat` are not silently downloaded as part of a normal model run. See {doc}`atomic_data` for explicit setup and discovery precedence.
