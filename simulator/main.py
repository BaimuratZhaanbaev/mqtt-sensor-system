import time
import json
import paho.mqtt.client as mqtt
import config
from battery_physics import BatterySimulator

# Создаем объект нашей виртуальной батареи
battery = BatterySimulator()

# Глобальный флаг работы симулятора
is_running = True

def on_connect(client, userdata, flags, rc, properties=None):
    print(f"Симулятор подключен к брокеру с кодом: {rc}")
    # Подписываемся на команды от зарядной станции
    client.subscribe(config.TOPIC_COMMANDS)

def on_message(client, userdata, msg):
    """Сюда прилетают команды от Qt-станции"""
    global is_running
    try:
        payload = json.loads(msg.payload.decode())
        print(f"Получена команда управления: {payload}")
        
        # 1. Поддержка старых одиночных команд (для обратной совместимости)
        command = payload.get("command")
        if command == "STOP_CHARGE":
            battery.change_mode("DISCHARGE")
        elif command == "TRIGGER_FIRE":
            battery.change_mode("THERMAL_RUNAWAY")
            
        # 2. Новая логика двунаправленного управления из QML-пульта
        action = payload.get("action")
        if action == "start":
            is_running = True
            print("[SYSTEM] Симулятор ЗАПУЩЕН")
        elif action == "stop":
            is_running = False
            print("[SYSTEM] Симулятор ОСТАНОВЛЕН")
        elif action == "set_mode":
            new_mode = payload.get("value")
            battery.change_mode(new_mode)
            
    except Exception as e:
        print(f"Ошибка обработки команды: {e}")

def main():
    client = mqtt.Client(callback_api_version=mqtt.CallbackAPIVersion.VERSION2)
    client.on_connect = on_connect
    client.on_message = on_message

    client.connect(config.MQTT_BROKER, config.MQTT_PORT, config.MQTT_KEEPALIVE)
    
    # Запуск сетевого потока MQTT в бэкграунде
    client.loop_start()

    print("Симулятор BMS запущен...")
    try:
        while True:
            if is_running:
                # Если симулятор активен — штатно обновляем физику батареи
                battery.update()

                telemetry = {
                    "battery_id": "bat_001",
                    "status": battery.mode,
                    "temperature": battery.temperature,
                    "voltage": battery.voltage,
                    "current": battery.current,
                    "timestamp": int(time.time())
                }
            else:
                # Если нажали СТОП — фиксируем значения, а статус ставим в OFFLINE
                telemetry = {
                    "battery_id": "bat_001",
                    "status": "OFFLINE",
                    "temperature": battery.temperature,
                    "voltage": 0.0,
                    "current": 0.0,
                    "timestamp": int(time.time())
                }

            # Отправка телеметрии в брокер
            client.publish(config.TOPIC_TELEMETRY, json.dumps(telemetry))
            print(f"Отправлено: {telemetry}")

            time.sleep(config.TICK_INTERVAL)

    except KeyboardInterrupt:
        print("Остановка симулятора...")
    finally:
        client.loop_stop()
        client.disconnect()

if __name__ == "__main__":
    main()