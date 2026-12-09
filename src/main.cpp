#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQmlContext>
#include <QFileSystemModel>
#include <QDir>
#include "projecttreemodel.h"

int main(int argc, char *argv[])
{
    QQuickStyle::setFallbackStyle(QStringLiteral("Fusion"));

    if (QQuickStyle::name().isEmpty()) {
        QQuickStyle::setStyle(QStringLiteral("org.kde.desktop"));
    }

    QGuiApplication app(argc, argv);

    ProjectTreeModel treeModel;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("projectTreeModel", &treeModel);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() {
            QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection
    );

    engine.loadFromModule("IoTMDDQML", "Main");

    return app.exec();
}
