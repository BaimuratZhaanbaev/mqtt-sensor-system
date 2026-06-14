#pragma once

#include <QObject>
#include <QtMqtt/QMqttClient>


// Опережающее объявление (Forward declaration), чтобы не раздувать заголовочный файл
class BatteryData;


class MqttClient : public QObject
{
    Q_OBJECT
public:
    explicit MqttClient(QObject* parent = nullptr);

    // Метод для запуска подключения к брокеру
    void connectToBroker();

    // Геттер для получения доступа к модели данных извне (например, из main.cpp)
    BatteryData* batteryData() const { return m_batteryData; }

    Q_INVOKABLE void sendControlCommand(const QString& action, const QString& value = "");

private slots:
    // Слот, который сработает при успешном подключении к брокеру
    void handleConnected();

    // Слот, который сработает при отключении
    void handleDisconnected();

    // Слот для перехвата сырых сообщений из сети и передачи их в парсер
    void handleMessageReceived(const QByteArray& message, const QMqttTopicName& topic);

private:
    QMqttClient* m_client;
    BatteryData* m_batteryData; // Указатель на наше хранилище данных батареи
};