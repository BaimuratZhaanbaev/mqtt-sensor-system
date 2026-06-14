#include "BatteryData.h"

BatteryData::BatteryData(QObject* parent) : QObject(parent) {}

void BatteryData::updateFromJson(const QJsonObject& json)
{
    // Безопасно извлекаем значения по ключам JSON пакета
    if (json.contains("battery_id")) {
        QString newId = json["battery_id"].toString();
        if (m_batteryId != newId) {
            m_batteryId = newId;
            emit batteryIdChanged(); // Оповещаем QML
        }
    }

    if (json.contains("status")) {
        QString newStatus = json["status"].toString();
        if (m_status != newStatus) {
            m_status = newStatus;
            emit statusChanged();
        }
    }

    if (json.contains("temperature")) {
        double newTemp = json["temperature"].toDouble();
        if (m_temperature != newTemp) {
            m_temperature = newTemp;
            emit temperatureChanged();
        }
    }

    if (json.contains("voltage")) {
        double newVolt = json["voltage"].toDouble();
        if (m_voltage != newVolt) {
            m_voltage = newVolt;
            emit voltageChanged();
        }
    }

    if (json.contains("current")) {
        double newCurrent = json["current"].toDouble();
        if (m_current != newCurrent) {
            m_current = newCurrent;
            emit currentChanged();
        }
    }
}
