// SPDX-License-Identifier: GPL-3.0-only
#include "glassregion.h"

#include <KWindowEffects>
#include <QBitmap>
#include <QPainter>
#include <QPainterPath>
#include <QQuickWindow>
#include <QTimer>

GlassRegion::GlassRegion(QObject *parent)
    : QObject(parent)
{
}

GlassRegion::~GlassRegion()
{
    if (m_window && !m_sent.isEmpty()) {
        KWindowEffects::enableBlurBehind(m_window, false);
    }
}

QQuickWindow *GlassRegion::window() const
{
    return m_window;
}

void GlassRegion::setWindow(QQuickWindow *window)
{
    if (m_window == window) {
        return;
    }
    if (m_window) {
        disconnect(m_window, nullptr, this, nullptr);
        m_window->removeEventFilter(this);
    }
    m_window = window;
    m_sent = QRegion();
    if (m_window) {
        m_window->installEventFilter(this);
        connect(m_window, &QWindow::visibleChanged, this, &GlassRegion::resend);
        connect(m_window, &QWindow::xChanged, this, &GlassRegion::resend);
        connect(m_window, &QWindow::yChanged, this, &GlassRegion::resend);
    }
    Q_EMIT windowChanged();
    scheduleUpdate();
}

bool GlassRegion::isEnabled() const
{
    return m_enabled;
}

void GlassRegion::setEnabled(bool enabled)
{
    if (m_enabled == enabled) {
        return;
    }
    m_enabled = enabled;
    Q_EMIT enabledChanged();
    scheduleUpdate();
}

void GlassRegion::add(QQuickItem *item)
{
    if (!item || m_items.contains(item)) {
        return;
    }
    QList<QMetaObject::Connection> connections;
    // Moving any ancestor moves the item in window coordinates, so watch the chain.
    for (QQuickItem *i = item; i; i = i->parentItem()) {
        connections << connect(i, &QQuickItem::xChanged, this, &GlassRegion::scheduleUpdate);
        connections << connect(i, &QQuickItem::yChanged, this, &GlassRegion::scheduleUpdate);
        connections << connect(i, &QQuickItem::visibleChanged, this, &GlassRegion::scheduleUpdate);
    }
    connections << connect(item, &QQuickItem::widthChanged, this, &GlassRegion::scheduleUpdate);
    connections << connect(item, &QQuickItem::heightChanged, this, &GlassRegion::scheduleUpdate);
    connections << connect(item, &QQuickItem::opacityChanged, this, &GlassRegion::scheduleUpdate);
    connections << connect(item, &QQuickItem::windowChanged, this, &GlassRegion::scheduleUpdate);
    connections << connect(item, &QObject::destroyed, this, [this, item] {
        m_items.remove(item);
        scheduleUpdate();
    });
    const int radiusIndex = item->metaObject()->indexOfProperty("radius");
    if (radiusIndex >= 0) {
        const QMetaProperty radius = item->metaObject()->property(radiusIndex);
        if (radius.hasNotifySignal()) {
            const QMetaMethod slot = metaObject()->method(metaObject()->indexOfMethod("scheduleUpdate()"));
            connections << connect(item, radius.notifySignal(), this, slot);
        }
    }
    m_items.insert(item, connections);
    scheduleUpdate();
}

void GlassRegion::remove(QQuickItem *item)
{
    const auto connections = m_items.take(item);
    for (const auto &c : connections) {
        disconnect(c);
    }
    scheduleUpdate();
}

bool GlassRegion::eventFilter(QObject *watched, QEvent *event)
{
    if (watched == m_window) {
        switch (event->type()) {
        case QEvent::Expose:
        case QEvent::Resize:
        case QEvent::Move:
        case QEvent::Show:
        case QEvent::PlatformSurface:
            resend();
            break;
        default:
            break;
        }
    }
    return QObject::eventFilter(watched, event);
}

void GlassRegion::resend()
{
    m_sent = QRegion();
    m_forced = true;
    scheduleUpdate();
}

void GlassRegion::scheduleUpdate()
{
    if (m_pending) {
        return;
    }
    m_pending = true;
    // Coalesce the many geometry changes of one layout pass into one request.
    QTimer::singleShot(0, this, [this] {
        m_pending = false;
        update();
    });
}

QRegion GlassRegion::computeRegion() const
{
    QRegion region;
    if (!m_window) {
        return region;
    }
    for (auto it = m_items.cbegin(); it != m_items.cend(); ++it) {
        QQuickItem *item = it.key();
        if (!item->isVisible() || !item->isVisible() || item->opacity() <= 0.01 || item->window() != m_window) {
            continue;
        }
        const QRectF rect = item->mapRectToScene(QRectF(0, 0, item->width(), item->height()));
        if (rect.isEmpty()) {
            continue;
        }
        const qreal radius = std::min(item->property("radius").toReal(), std::min(rect.width(), rect.height()) / 2);
        if (radius <= 0) {
            region += rect.toAlignedRect();
            continue;
        }
        // Rasterise the rounded rectangle: QRegion has no curves of its own.
        const QRect bounds = rect.toAlignedRect();
        QBitmap bitmap(bounds.size());
        bitmap.fill(Qt::color0);
        QPainter painter(&bitmap);
        painter.setPen(Qt::NoPen);
        painter.setBrush(Qt::color1);
        QPainterPath path;
        path.addRoundedRect(rect.translated(-bounds.topLeft()), radius, radius);
        painter.drawPath(path);
        painter.end();
        region += QRegion(bitmap).translated(bounds.topLeft());
    }
    return region;
}

void GlassRegion::update()
{
    if (!m_window) {
        return;
    }
    const QRegion region = m_enabled ? computeRegion() : QRegion();
    if (region == m_sent && !m_forced) {
        return;
    }
    m_sent = region;
    m_forced = false;
    if (!m_window->handle() || !m_window->isVisible()) {
        return; // no surface yet; Show/Expose sends it
    }
    // An empty region would mean "the whole window" to KWindowEffects: turn blur off instead.
    KWindowEffects::enableBlurBehind(m_window, !region.isEmpty(), region);
}
