import math
import random
import config

class BatterySimulator:

    def __init__(self):

        # Физические параметры системы
        self.temperature = config.START_TEMP
        self.voltage = config.START_VOLTAGE
        self.current = config.IDLE_CURRENT
        
        # Возможные режимы: "NORMAL_CHARGE", "THERMAL_RUNAWAY", "SHORT_CIRCUIT", "DISCHARGE", "IDLE"
        self.mode = "NORMAL_CHARGE" 
        self.step = 0

        # Точка отсчета для экспоненциальных режимов
        self.trigger_temperature = config.START_TEMP


    def change_mode(self, new_mode):

        """Метод для безопасного переключения режимов симулятора"""

        # Проверяем, что такой режим вообще существует в нашей системе
        valid_modes = ["NORMAL_CHARGE", "THERMAL_RUNAWAY", "SHORT_CIRCUIT", "DISCHARGE", "IDLE"]
        if new_mode not in valid_modes:
            print(f"[SIMULATOR ERROR] Неизвестный режим: {new_mode}")
            return

        # Проверяем, не совпадает ли новый режим с текущим
        if new_mode == self.mode:
            # Если режим тот же самый — игнорируем вызов, чтобы не сбрасывать self.step
            return 

        # Если режим действительно изменился — меняем его и сбрасываем счетчик
        print(f"[SIMULATOR] Режим изменен с {self.mode} на: {new_mode}")
        self.mode = new_mode
        self.step = 0

        # Запоминаем температуру, при которой случилась авария
        self.trigger_temperature = self.temperature



    def update(self):

        """Обсчет физики на каждом шаге времени (1 шаг = 1 секунда)"""

        # Шаг опроса датчиков
        self.step += config.TICK_INTERVAL     
        # Добавляем случайный шум датчика (белый шум)
        noise = random.uniform(-config.NOISE_AMPLITUDE, config.NOISE_AMPLITUDE)

        # Нормальная зарядка
        if self.mode == "NORMAL_CHARGE":
            # Плавно греется при зарядке (+0.03 градуса в сек)

            self.current = config.CHARGE_CURRENT_MAX  # Стабильный зарядный ток 5А
            self.temperature += config.HEATING_RATE_NORMAL + noise / 10 

            # Имитируем режим постоянного тока: вольтаж растет
            if self.voltage < config.CV_START_VOLTAGE:
                self.voltage += config.VOLTAGE_INC_CC
            # На подходе к 4.2В ток начинает падать (режим постоянного напряжения)
            elif self.voltage >= config.CV_START_VOLTAGE and self.voltage < config.MAX_VOLTAGE:
                self.voltage += config.VOLTAGE_INC_CV
                self.current = max(config.CHARGE_CURRENT_MIN, self.current - config.CURRENT_DEC_CV)
            else:
                self.current = config.IDLE_CURRENT  # Зарядка окончена
            
        # Тепловой разгон
        elif self.mode == "THERMAL_RUNAWAY":
            # Экспоненциальный взрывной рост температуры

            self.current = config.IDLE_CURRENT
            # Разгон стартует строго с той температуры, которая была
            self.temperature = self.trigger_temperature + (math.exp(self.step * config.THERMAL_RUNAWAY_COEFF) - 1) + noise
            
        # Внутреннее короткое замыкание
        elif self.mode == "SHORT_CIRCUIT":
            # Мгновенное падение напряжения и резкий скачок температуры

            self.current = config.SHORT_CIRCUIT_CURRENT + noise  # Теперь ток не равен нулю
            self.voltage = max(config.MIN_VOLTAGE, self.voltage - config.VOLTAGE_DROP_SHORT)
            self.temperature += config.HEATING_RATE_SHORT + noise

            # Если раскалилось, КЗ переходит тепловой разгон
            if self.temperature >= config.SHORT_TO_RUNAWAY_THRESHOLD:
                print("[SIMULATOR] КЗ привело к разрушению сепаратора! Активация Thermal Runaway!")
                self.change_mode("THERMAL_RUNAWAY")

        # Поездка / Разряд
        elif self.mode == "DISCHARGE":
            # Имитация поездки: батарея остывает/греется от нагрузки, вольтаж падает
            
            self.current = config.DISCHARGE_CURRENT_BASE + random.uniform(-config.DISCHARGE_CURRENT_NOISE, config.DISCHARGE_CURRENT_NOISE)
            self.voltage = max(config.MIN_VOLTAGE, self.voltage - config.VOLTAGE_STEP_DISCHARGE)
            self.temperature = config.TEMP_DISCHARGE_BASE + math.sin(self.step * config.TEMP_WAVE_SPEED) * config.TEMP_WAVE_AMPLITUDE + noise
        
        # Состояние покоя
        elif self.mode == "IDLE":
            # Батарея не совершает работы, поэтому плавно остывает до температуры среды

            self.current = config.IDLE_CURRENT
            
            # Вычисляем разницу с комнатной температурой
            temp_diff = abs(self.temperature - config.START_TEMP)

            # Чем больше разница, тем быстрее меняется температура
            speed_modifier = temp_diff * config.THERMAL_EXCHANGE_FACTOR

            if self.temperature > config.START_TEMP:
                # Остывание
                self.temperature -= max(0.001, speed_modifier)
            elif self.temperature < config.START_TEMP:
                # Нагрев идет чуть медленнее
                self.temperature += max(0.001, speed_modifier * config.HEATING_SLOWDOWN_FACTOR)


        # Защита от выхода за рамки здравого смысла
        self.temperature = max(config.TEMP_LIMIT_MIN, min(self.temperature, config.TEMP_LIMIT_MAX))
        
        # Округляем для JSON
        self.temperature = round(self.temperature, 2)
        self.voltage = round(self.voltage, 3)
        self.current = round(self.current, 1)
