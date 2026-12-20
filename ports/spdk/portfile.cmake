vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO spdk/spdk
    REF v26.09
    SHA512 dac43339b501aaab7f33a038567164d5ca249a035124001f0117576646afa6c0512e184944de580a2e8eb769c0c2b6a5564ea2aab670e29c4fa67cb2449f1181
)
# Static SPDK cannot link an external ISA-L. Select the upstream software
# CRC paths when building from the release archive without submodules.
vcpkg_replace_string("${SOURCE_PATH}/configure"
    [=[if [[ "${CONFIG[ISAL_INSTALLED]}" = "y" ]]; then]=]
    [=[if [[ ! -f "$rootdir"/isa-l/autogen.sh ]]; then
    CONFIG[ISAL]=n
elif [[ "${CONFIG[ISAL_INSTALLED]}" = "y" ]]; then]=])

file(STRINGS "${CURRENT_INSTALLED_DIR}/lib/pkgconfig/libdpdk.pc" dpdk_version REGEX "^Version:")
if(NOT dpdk_version STREQUAL "Version: 26.07.0")
    message(FATAL_ERROR "SPDK 26.09 needs the dpdk 26.7 override in the consuming vcpkg.json")
endif()

vcpkg_cmake_get_vars(cmake_vars)
include("${cmake_vars}")
set(ENV{CC} "${VCPKG_DETECTED_CMAKE_C_COMPILER}")
set(ENV{CXX} "${VCPKG_DETECTED_CMAKE_CXX_COMPILER}")
set(ENV{CFLAGS} "-I${CURRENT_INSTALLED_DIR}/include")
set(ENV{LDFLAGS} "-L${CURRENT_INSTALLED_DIR}/lib")
set(ENV{PKG_CONFIG_PATH} "${CURRENT_INSTALLED_DIR}/lib/pkgconfig")
x_vcpkg_get_python_packages(PYTHON_VERSION 3 PACKAGES PyYAML==6.0.3 Jinja2==3.1.6 tabulate==0.9.0)

vcpkg_execute_required_process(
    COMMAND ./configure "--with-dpdk=${CURRENT_INSTALLED_DIR}" --target-arch=x86-64-v2
        --disable-tests --disable-unit-tests --disable-examples --disable-apps
        --without-nvme-cuse --without-isal-crypto --without-vhost --without-virtio --without-fsdev
    WORKING_DIRECTORY "${SOURCE_PATH}"
    LOGNAME "configure-${TARGET_TRIPLET}"
)
vcpkg_execute_required_process(
    COMMAND make "-j${VCPKG_CONCURRENCY}"
    WORKING_DIRECTORY "${SOURCE_PATH}"
    LOGNAME "build-${TARGET_TRIPLET}"
)

file(INSTALL "${SOURCE_PATH}/build/include/spdk" DESTINATION "${CURRENT_PACKAGES_DIR}/include"
    FILES_MATCHING PATTERN "*.h")
# Omit configure-time paths from the installed public header.
set(config "${CURRENT_PACKAGES_DIR}/include/spdk/config.h")
file(READ "${config}" header)
string(REGEX REPLACE "#define SPDK_CONFIG_(DPDK_[A-Z_]*DIR|ENV) [^\n]*\n" "" header "${header}")
file(WRITE "${config}" "${header}")

set(nvme_libraries nvme vmd env_dpdk sock_posix sock keyring dma trace rpc jsonrpc json util log)
set(nvmf_libraries event event_nvmf event_bdev event_accel event_iobuf event_keyring
    event_vmd event_scheduler event_sock nvmf bdev bdev_malloc bdev_null bdev_nvme
    env_dpdk_rpc keyring_file accel notify thread init)
set(archives ${nvme_libraries} ${nvmf_libraries})
list(TRANSFORM archives PREPEND "${SOURCE_PATH}/build/lib/libspdk_")
list(TRANSFORM archives APPEND ".a")
file(INSTALL ${archives} DESTINATION "${CURRENT_PACKAGES_DIR}/lib")
configure_file("${CURRENT_PORT_DIR}/unofficial-spdk-config.cmake.in"
    "${CURRENT_PACKAGES_DIR}/share/unofficial-spdk/unofficial-spdk-config.cmake" @ONLY)
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE"
    "${SOURCE_PATH}/licenses/bsd-3-clause.txt" "${SOURCE_PATH}/licenses/bsd-2-clause.txt")
