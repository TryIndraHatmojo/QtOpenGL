#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QtQml>
#include "openglrenderer.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Register the OpenGL renderer type
    qmlRegisterType<OpenGLRenderer>("OpenGL", 1, 0, "OpenGLRenderer");

    QQmlApplicationEngine engine;
    const QUrl url(QStringLiteral("qrc:/QtOpenGLPart4/Main.qml"));
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}
