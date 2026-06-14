
#pragma once

#include <QObject>
#include <QString>
#include <QJsonObject>

class BatteryData : public QObject
{
    Q_OBJECT

        // Свойства, которые будут напрямую видны в QML коде
        Q_PROPERTY(QString batteryId READ batteryId NOTIFY batteryIdChanged)
        Q_PROPERTY(QString status READ status NOTIFY statusChanged)
        Q_PROPERTY(double temperature READ temperature NOTIFY temperatureChanged)
        Q_PROPERTY(double voltage READ voltage NOTIFY voltageChanged)
        Q_PROPERTY(double current READ current NOTIFY currentChanged)

public:
    explicit BatteryData(QObject* parent = nullptr);

    // Геттеры (методы чтения данных)
    QString batteryId() const { return m_batteryId; }
    QString status() const { return m_status; }
    double temperature() const { return m_temperature; }
    double voltage() const { return m_voltage; }
    double current() const { return m_current; }

    // Главный метод: обновление состояния из пропарсенного JSON
    void updateFromJson(const QJsonObject& json);

signals:
    // Сигналы уведомления интерфейса об изменениях
    void batteryIdChanged();
    void statusChanged();
    void temperatureChanged();
    void voltageChanged();
    void currentChanged();

private:
    QString m_batteryId = "unknown";
    QString m_status = "OFFLINE";
    double m_temperature = 0.0;
    double m_voltage = 0.0;
    double m_current = 0.0;
};