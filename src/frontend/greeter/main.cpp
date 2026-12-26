/*
 * SPDX-FileCopyrightText: David Edmundson
 *
 * SPDX-License-Identifier: LGPL-2.0-or-later
 */

#include <QColor>
#include <QCommandLineOption>
#include <QCommandLineParser>
#include <QFont>
#include <QGuiApplication>
#include <QObject>
#include <QQmlContext>
#include <QQuickView>
#include <QScreen>
#include <QSurfaceFormat>

#include <KConfigGroup>
#include <KLocalizedQmlContext>
#include <KLocalizedString>
#include <KSharedConfig>
#include <LayerShellQt/Window>
#include <PlasmaQuick/PlasmaQuick>
#include <kworkspace6/sessionmanagement.h>

#include "backend/GreeterProxy.h"
#include "mockbackend/MockGreeterProxy.h"

#include "blurscreenbridge.h"
#include "greetereventfilter.h"
#include "models/sessionmodel.h"
#include "models/usermodel.h"
#include "plasmaloginsettings.h"
#include "stateconfig.h"

class DynamicThemeBridge : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool available READ available CONSTANT)
    Q_PROPERTY(QColor primary READ primary CONSTANT)
    Q_PROPERTY(QColor surface READ surface CONSTANT)
    Q_PROPERTY(QColor onSurface READ onSurface CONSTANT)
    Q_PROPERTY(QColor error READ error CONSTANT)

public:
    explicit DynamicThemeBridge(QObject *parent = nullptr)
        : QObject(parent)
    {
        const auto config = KSharedConfig::openConfig(QStringLiteral("kdeglobals"));
        const KConfigGroup selection = config->group(QStringLiteral("Colors:Selection"));
        const KConfigGroup window = config->group(QStringLiteral("Colors:Window"));

        const QColor selBg = selection.readEntry(QStringLiteral("BackgroundNormal"), QColor());
        const QColor winBg = window.readEntry(QStringLiteral("BackgroundNormal"), QColor());
        const QColor winFg = window.readEntry(QStringLiteral("ForegroundNormal"), QColor());
        const QColor negFg = window.readEntry(QStringLiteral("ForegroundNegative"), QColor());

        if (selBg.isValid() && winBg.isValid() && winFg.isValid()) {
            m_available = true;
            m_primary = selBg;
            m_surface = winBg;
            m_onSurface = winFg;
            m_error = negFg.isValid() ? negFg : QColor();
        }
    }

    bool available() const { return m_available; }
    QColor primary() const { return m_primary; }
    QColor surface() const { return m_surface; }
    QColor onSurface() const { return m_onSurface; }
    QColor error() const { return m_error; }

private:
    bool m_available = false;
    QColor m_primary;
    QColor m_surface;
    QColor m_onSurface;
    QColor m_error;
};

class LoginGreeter : public QObject
{
    Q_OBJECT
public:
    explicit LoginGreeter(QObject *parent = nullptr)
        : QObject(parent)
        , m_engine(PlasmaQuick::globalEngine())
    {
        KLocalization::setupLocalizedContext(m_engine.get());

        connect(qApp, &QGuiApplication::screenAdded, this, [this](QScreen *screen) {
            createWindowForScreen(screen);
        });
        for (QScreen *screen : qApp->screens()) {
            createWindowForScreen(screen);
        }
    }
    static void setTestModeEnabled(bool testModeEnabled);
    static bool testModeEnabled();

private:
    void createWindowForScreen(QScreen *screen)
    {
        if (screen->geometry().isNull()) {
            return;
        }

        auto *window = new QQuickView(m_engine.get(), nullptr);
        window->QObject::setParent(this);
        window->setScreen(screen);
        window->setColor(s_testMode ? Qt::darkGray : Qt::transparent);

        connect(qApp, &QGuiApplication::screenRemoved, window, [window](QScreen *screenRemoved) {
            if (screenRemoved == window->screen()) {
                delete window;
            }
        });

        window->setGeometry(screen->geometry());

        if (auto layerShellWindow = LayerShellQt::Window::get(window)) {
            layerShellWindow->setScope(QStringLiteral("plasma-login-greeter"));
            layerShellWindow->setLayer(LayerShellQt::Window::LayerTop);
            layerShellWindow->setExclusiveZone(-1);
            layerShellWindow->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityExclusive);
            layerShellWindow->setScreen(screen);
        }

        window->setResizeMode(QQuickView::SizeRootObjectToView);

        // MeoMain is presentation-only and wraps the upstream-compatible Main
        // greeter. Authentication/session handling remains in the existing
        // Plasma Login Manager QML/C++ objects.
        window->setSource(QUrl("qrc:/qt/qml/org/kde/plasma/login/MeoMain.qml"));
        window->show();
    }

    static bool s_testMode;
    std::shared_ptr<QQmlEngine> m_engine;
};

bool LoginGreeter::s_testMode = false;

void LoginGreeter::setTestModeEnabled(bool testModeEnabled)
{
    s_testMode = testModeEnabled;
}

bool LoginGreeter::testModeEnabled()
{
    return s_testMode;
}

int main(int argc, char *argv[])
{
    KLocalizedString::setApplicationDomain(QByteArrayLiteral("plasma-login"));

    QCommandLineParser parser;
    parser.addOption(QCommandLineOption(QStringLiteral("test"), QStringLiteral("Run in test mode")));
    parser.addHelpOption();

    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("Meo Login"));
    app.setApplicationDisplayName(QStringLiteral("Meo Login"));
    app.setOrganizationName(QStringLiteral("MeoArch"));
    // MeoUI plain/UI typography is Roboto. Brand/display surfaces opt into
    // Comfortaa in QML; ordinary Plasma/Kirigami controls inherit this font.
    app.setFont(QFont(QStringLiteral("Roboto")));

    app.setQuitOnLastWindowClosed(false);

    parser.process(app);
    LoginGreeter::setTestModeEnabled(parser.isSet(QStringLiteral("test")));

    auto format = QSurfaceFormat::defaultFormat();
    format.setOption(QSurfaceFormat::ResetNotification);
    QSurfaceFormat::setDefaultFormat(format);

    QQuickWindow::setDefaultAlphaBuffer(true);
    if (LoginGreeter::testModeEnabled()) {
        qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "Authenticator", new MockGreeterProxy);
    } else {
        qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "Authenticator", new PLASMALOGIN::GreeterProxy);
    }
    qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "SessionModel", new SessionModel);
    qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "UserModel", new UserModel);
    qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "SessionManagement", new SessionManagement());
    qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "Settings", &PlasmaLoginSettings::getInstance());
    qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "StateConfig", StateConfig::self());
    qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "BlurScreenBridge", new BlurScreenBridge);
    qmlRegisterSingletonInstance("org.kde.plasma.login", 0, 1, "DynamicTheme", new DynamicThemeBridge);
    qmlRegisterType<GreeterEventFilter>("org.kde.plasma.login", 0, 1, "GreeterEventFilter");

    LoginGreeter greeter;
    return app.exec();
}

#include "main.moc"
