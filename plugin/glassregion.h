// SPDX-License-Identifier: GPL-3.0-only
#pragma once

#include <QHash>
#include <QObject>
#include <QPointer>
#include <QQuickItem>
#include <QQuickWindow>
#include <QRegion>

/*
 * Blur behind a set of rounded rectangles of one window, and nothing else.
 *
 * A window without a background (the popup) is mostly transparent: only its glass
 * modules should blur what is behind them. Each module registers itself with add();
 * the region is the union of the visible modules' rounded rectangles (radius from
 * their `radius` property), mapped into the window. It is sent to the compositor
 * with KWindowEffects whenever a module moves, resizes, shows, hides or changes
 * radius.
 *
 * Others may write the same window's blur too: PlasmaQuick::Dialog switches blur off
 * for a NoBackground dialog whenever it is exposed, resized or moved, and a surface
 * loses its blur when it is unmapped. So after every such window event the region is
 * sent again, queued so that it lands after the window's own handling of the event.
 */
class GlassRegion : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QQuickWindow *window READ window WRITE setWindow NOTIFY windowChanged)
    Q_PROPERTY(bool enabled READ isEnabled WRITE setEnabled NOTIFY enabledChanged)

public:
    explicit GlassRegion(QObject *parent = nullptr);
    ~GlassRegion() override;

    QQuickWindow *window() const;
    void setWindow(QQuickWindow *window);
    bool isEnabled() const;
    void setEnabled(bool enabled);

    Q_INVOKABLE void add(QQuickItem *item);
    Q_INVOKABLE void remove(QQuickItem *item);
    // Recompute and send now (normally scheduled automatically).
    Q_INVOKABLE void update();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

Q_SIGNALS:
    void windowChanged();
    void enabledChanged();

private Q_SLOTS:
    void scheduleUpdate();
    void resend();

private:
    QRegion computeRegion() const;

    QPointer<QQuickWindow> m_window;
    QHash<QQuickItem *, QList<QMetaObject::Connection>> m_items;
    bool m_enabled = true;
    bool m_pending = false;
    bool m_forced = false;
    QRegion m_sent;
};
