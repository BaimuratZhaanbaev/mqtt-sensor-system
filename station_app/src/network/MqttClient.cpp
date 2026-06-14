#include "MqttClient.h"
#include "../models/BatteryData.h" // Подключаем модель, так как работаем с её методами
#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>


MqttClient::MqttClient(QObject* parent) : QObject(parent)
{
    // Инициализируем сетевой клиент MQTT
    m_client = new QMqttClient(this);
    m_client->setHostname("127.0.0.1");
    m_client->setPort(1883);

    // Инициализируем модель данных батареи, привязывая её память к этому клиенту
    m_batteryData = new BatteryData(this);

    // Соединяем сигналы низкоуровневого клиента с нашими обработчиками
    connect(m_client, &QMqttClient::connected, this, &MqttClient::handleConnected);
    connect(m_client, &QMqttClient::disconnected, this, &MqttClient::handleDisconnected);
    connect(m_client, &QMqttClient::messageReceived, this, &MqttClient::handleMessageReceived);
}

// Реализация самого метода отправки команд (вставлять вне других функций)
void MqttClient::sendControlCommand(const QString& action, const QString& value) {
    // Проверяем, подключен ли клиент к брокеру
    if (!m_client || m_client->state() != QMqttClient::Connected) {
        qWarning() << "[MQTT ERROR] Попытка отправить команду без подключения к брокеру!";
        return;
    }

    // Формируем JSON-пакет: {"action": "set_mode", "value": "THERMAL_RUNAWAY"}
    QJsonObject jsonObj;
    jsonObj["action"] = action;
    if (!value.isEmpty()) {
        jsonObj["value"] = value;
    }

    QJsonDocument doc(jsonObj);
    QByteArray jsonData = doc.toJson(QJsonDocument::Compact);

    // ВАЖНО: Публикуем строго в топик, который слушает твой Python-скрипт!
    m_client->publish(QMqttTopicName("device/bat_001/commands"), jsonData);

    qDebug() << "[MQTT LOG] Отправлена команда в симулятор:" << jsonData;
}

void MqttClient::connectToBroker()
{
    qDebug() << "[C++ MQTT] Попытка подключения к брокеру..." << m_client->hostname() << ":" << m_client->port();
    m_client->connectToHost();
}

void MqttClient::handleConnected()
{
    qDebug() << "[C++ MQTT] Успешно подключено к Mosquitto!";

    // Подписываемся на топик телеметрии нашего самоката/батареи
    QString topicName = "device/bat_001/telemetry";
    auto subscription = m_client->subscribe(topicName);

    if (!subscription) {
        qDebug() << "[C++ MQTT] Ошибка: Не удалось оформить подписку на топик:" << topicName;
    }
    else {
        qDebug() << "[C++ MQTT] Успешная подписка на топик:" << topicName;
    }
}

void MqttClient::handleDisconnected()
{
    qDebug() << "[C++ MQTT] Соединение с брокером потеряно.";
}

void MqttClient::handleMessageReceived(const QByteArray& message, const QMqttTopicName& topic)
{
    // 1. Превращаем сырой массив байт из сети в структурированный JSON-документ
    QJsonParseError parseError;
    QJsonDocument doc = QJsonDocument::fromJson(message, &parseError);

    // Если прилетел "битый" пакет — логируем ошибку и выходим, чтобы программа не упала
    if (parseError.error != QJsonParseError::NoError) {
        qDebug() << "[Parser Error] Ошибка парсинга JSON:" << parseError.errorString();
        return;
    }

    // 2. Извлекаем корневой JSON-объект (содержимое фигурных скобок)
    QJsonObject jsonObj = doc.object();

    // 3. Отдаем объект нашей модели данных на обновление внутренних переменных
    m_batteryData->updateFromJson(jsonObj);

    // Тестовый вывод в консоль: проверяем, что данные УСПЕШНО легли в C++ поля модели
    qDebug() << "[Model Synced] ID:" << m_batteryData->batteryId()
        << " | Temp:" << m_batteryData->temperature() << "°C"
        << " | Volt:" << m_batteryData->voltage() << "V"
        << " | Curr:" << m_batteryData->current() << "A"
        << " | Status:" << m_batteryData->status();
}