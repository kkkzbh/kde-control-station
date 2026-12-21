cmake_minimum_required(VERSION 3.16)

project(kde-control-station)

find_package(ECM REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH} ${CMAKE_MODULE_PATH})
find_package(Qt6 REQUIRED COMPONENTS Gui Qml Quick)
include(KDEInstallDirs6)
find_package(Plasma REQUIRED)
find_package(KF6WindowSystem REQUIRED)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
include(ECMQmlModule)

add_subdirectory(plugin)

# Install under the plugin Id from metadata.json, the name Plasma looks the applet up by.
file(READ ${CMAKE_CURRENT_SOURCE_DIR}/package/metadata.json METADATA)
string(JSON PLUGIN_ID GET ${METADATA} KPlugin Id)
plasma_install_package(package ${PLUGIN_ID})
