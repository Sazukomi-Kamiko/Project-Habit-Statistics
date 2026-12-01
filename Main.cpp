#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QQuickWindow>
#include "managers/AppController.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("HABITKIT"));
    app.setOrganizationName(QStringLiteral("HabitKitStudio"));

#ifdef Q_OS_ANDROID
    // Gunakan NativeTextRendering khusus Android agar emoji dan simbol tidak pecah atau terpotong
    QQuickWindow::setTextRenderType(QQuickWindow::NativeTextRendering);
#endif

    // Gunakan style Basic agar kustomisasi warna kartu dan tombol konsisten di Windows & Android
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    AppController appController;

    QQmlApplicationEngine engine;
    // Mendaftarkan objek C++ agar dapat dipanggil langsung di seluruh file QML dengan nama "appController"
    engine.rootContext()->setContextProperty(QStringLiteral("appController"), &appController);

    const QUrl url(QStringLiteral("qrc:/qt/qml/HABITKIT/qml/Main.qml"));
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}