#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QUrl>
#include "network/MqttClient.h"
#include "models/BatteryData.h"

int main(int argc, char* argv[])
{
    // Говорим Qt использовать правильный вывод под Windows, поддерживающий UTF-8
    qputenv("QT_ASSUME_STDERR_HAS_CONSOLE", "1");
    qputenv("QT_FORCE_STDERR_LOGGING", "1");

    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // Создаем экземпляр MQTT клиента
    MqttClient mqttClient;
    // Запускаем асинхронное подключение к брокеру
    mqttClient.connectToBroker();

    // СВЯЗЫВАНИЕ: Регистрируем указатель на mqttClient в QML под именем "backend"
    engine.rootContext()->setContextProperty("backend", &mqttClient);

    // Для удобства регистрируем прямую ссылку на модель батареи под именем "battery"
    engine.rootContext()->setContextProperty("battery", mqttClient.batteryData());

    // Указываем относительный путь к нашему QML файлу
    //const QUrl url(QStringLiteral("qrc:/qt/qml/station_app/src/ui/main.qml"));

    // Либо, если qrc ресурсы пока не настроены, можно загрузить напрямую из файла (для тестов):
    const QUrl url(QStringLiteral("qrc:/station_app/src/ui/main.qml"));

    // Проверяем, успешно ли загрузился QML, чтобы приложение не падало молча
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
        &app, [url](QObject* obj, const QUrl& objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        }, Qt::QueuedConnection);

    engine.load(url);

    return app.exec();
}
