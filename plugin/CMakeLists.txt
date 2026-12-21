# org.kde.plasma.controlstation: native helpers for the applet's QML.
add_library(controlstationplugin MODULE plugin.cpp glassregion.cpp)
# KDECMakeSettings drops the "lib" prefix of MODULE targets; QML looks for libcontrolstationplugin.so.
set_target_properties(controlstationplugin PROPERTIES PREFIX "lib")

target_link_libraries(controlstationplugin PRIVATE
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    KF6::WindowSystem
)

install(TARGETS controlstationplugin DESTINATION ${KDE_INSTALL_QMLDIR}/org/kde/plasma/controlstation)
install(FILES qmldir DESTINATION ${KDE_INSTALL_QMLDIR}/org/kde/plasma/controlstation)
