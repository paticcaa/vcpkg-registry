vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO ivanallen/uuid_v4
    REF "v${VERSION}"
    SHA512 c0c4ca5cb83f721bf2e2cf7b61302daf861716b8f36994d60736844ca2e7fd20c59d5cddd8999f3dec85ac3042b6c70dbacd51468cd68f7cf4b4a54bc937dcd8
)

file(INSTALL "${SOURCE_PATH}/uuid_v4.h" "${SOURCE_PATH}/endianness.h"
    DESTINATION "${CURRENT_PACKAGES_DIR}/include/uuid_v4")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
