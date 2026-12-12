// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once

#include <QQmlEngine>
#include <memory>

#if __has_include(<PlasmaQuick/PlasmaQuick>)
#include <PlasmaQuick/PlasmaQuick>
#else
#include <PlasmaQuick/SharedQmlEngine>
#endif

inline std::shared_ptr<QQmlEngine> plasmaLoginEngine()
{
#if __has_include(<PlasmaQuick/PlasmaQuick>)
    return PlasmaQuick::globalEngine();
#else
    // Plasma 6.7 exposes its shared engine through the component loader.
    return PlasmaQuick::SharedQmlEngine().engine();
#endif
}
