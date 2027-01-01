# xstar-tools documentation

`xstar-tools` provides Python, command-line, shared-C++, and native interfaces for XSTAR atomic data and source-faithful XSTAR execution. Distribution/productization versions evolve independently from the accepted scientific revision.

Linux (x86-64 and ARM64) is the primary platform for scientific modeling, development, and HPC; macOS and Windows are additional non-MPI platforms. The five-platform native wheel qualification (0.6.91.4) was accepted for CPython 3.13. Conda-forge build targets cover the same five architectures, including Windows x86-64 (CI accepted). Begin with {doc}`user/installation` and consult {doc}`developer/cross_platform_portability_status` and {doc}`developer/conda_packaging` for qualification and publication details. The separate optional full-model ARM64 comparison remains **NOT_RUN**.

For a self-contained native modeling reference, start with {doc}`cpp/xstar_parameters`, {doc}`science/physical_model`, and {doc}`cpp/xstar_products`.

```{toctree}
:maxdepth: 2
:caption: User guide

user/index
```

```{toctree}
:maxdepth: 2
:caption: Python guide

python/index
```

```{toctree}
:maxdepth: 2
:caption: Python API

api/index
```

```{toctree}
:maxdepth: 2
:caption: C++ and CLI

cpp/index
```

```{toctree}
:maxdepth: 2
:caption: Developer guide

developer/index
```

```{toctree}
:maxdepth: 2
:caption: Science guide

science/index
```

```{toctree}
:maxdepth: 1
:caption: History

history/index
```

Useful starting points:

- {doc}`user/installation` — installation and native source-build prerequisites;
- {doc}`user/cli` — current command-line entry points and compatibility commands;
- {doc}`user/atomic_data` — `atdb.fits` / `coheat.dat` discovery and setup;
- {doc}`python/index` — Python execution, atomic-data, output, and XSPEC-table workflows;
- {doc}`cpp/index` — complete native executable reference;
- {doc}`developer/qualification` — current compact qualification/freeze policy.
