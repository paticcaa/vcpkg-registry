# paticcaa vcpkg registry

This Git registry adds UUID and SPDK support and extends the Microsoft OpenTelemetry port. Use the built-in registry for all other dependencies.

| Port | Source | Usage |
| --- | --- | --- |
| `opentelemetry-cpp` | [Microsoft vcpkg 1.30.0](https://github.com/microsoft/vcpkg/tree/9818f30a97c7d9a6e00fc86708cd065773d16ec8/ports/opentelemetry-cpp) | Adds opt-in `stl-cxx23` and `abi-v2` features. The upstream defaults are unchanged. |
| `uuid-v4` | [ivanallen/uuid_v4 v1.0.1](https://github.com/ivanallen/uuid_v4/tree/v1.0.1) | Include `<uuid_v4/uuid_v4.h>` and enable AVX2. |
| `spdk` | [SPDK v26.09](https://github.com/spdk/spdk/tree/v26.09) | Link `unofficial::spdk::nvme` or `unofficial::spdk::nvmf` after `find_package(unofficial-spdk CONFIG REQUIRED)`. |

The SPDK port targets native x86-64 Linux with static libraries. It packages the NVMe, VMD, DPDK environment, POSIX sockets and NVMe-oF over TCP (malloc, null and NVMe block devices). It uses SPDK's software CRC paths so the build needs no ISA-L submodule. The separate erasure coding example uses Microsoft's `isal` port.

## Use with a vcpkg manifest

Add the following registry to `vcpkg-configuration.json`. Replace the baseline with the full commit from `git rev-parse HEAD` in this checkout. Keep Microsoft's `builtin-baseline` in the project manifest.

```json
{
  "registries": [
    {
      "kind": "git",
      "repository": "https://github.com/paticcaa/vcpkg-registry.git",
      "baseline": "<registry commit>",
      "packages": [ "opentelemetry-cpp", "spdk", "uuid-v4" ]
    }
  ]
}
```

SPDK 26.09 checks the DPDK PCI ABI at startup. Pin the official `dpdk` port to `26.7` in the consuming manifest's `overrides`. [Pain](https://github.com/paticcaa/pain) uses the `x64-linux-release` triplet for both host and target.

The OpenTelemetry recipe and patch come from Microsoft vcpkg under [MIT](ports/opentelemetry-cpp/LICENSE.txt). Include `opentelemetry-cpp` in the registry mapping for a consumer that requests these features. Check compatibility before combining clients with different OpenTelemetry ABI requirements in one dependency graph.

## Maintain a port

1. Update its source version and SHA-512 digest, or increment `port-version` for a packaging change.
2. Format the manifest with `vcpkg format-manifest ports/<name>/vcpkg.json` and stage the port.
3. Use `git write-tree --prefix=ports/<name>/` to obtain the staged tree ID. Prepend it to the appropriate file in `versions/` and update `versions/baseline.json`. Keep published versions intact.
4. Commit both the port and database. Test the new baseline with a local `file://` Git URL in a consumer before publishing.
