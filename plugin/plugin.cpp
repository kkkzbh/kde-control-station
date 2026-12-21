// SPDX-License-Identifier: GPL-3.0-only
#include "glassregion.h"

#include <QQmlEngine>
#include <QQmlExtensionPlugin>

class ControlStationPlugin : public QQmlExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)

public:
    void registerTypes(const char *uri) override
    {
        Q_ASSERT(QLatin1String(uri) == QLatin1String("org.kde.plasma.controlstation"));
        qmlRegisterType<GlassRegion>(uri, 1, 0, "GlassRegion");
    }
};

#include "plugin.moc"
