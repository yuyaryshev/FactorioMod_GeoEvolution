# GeoEvolution · 0.1.0

Factorio 2.1.28 · English / Русский · experimental

Nauvis nests grow stronger with distance from (0, 0). Taking a break, polluting the map or clearing a base does not permanently raise their level. Pollution can still provoke attacks. Other planets keep their own evolution.

[Download the ZIP](dist/geo-evolution_0.1.0.zip) · [Баланс и замеры](docs/actual/balance.md) · [Тесты](docs/actual/tests.md) · [Сверка с аналогом](docs/proposed/plan.md)

**Back up your save first.** Copy the intact ZIP into the mods directory of a separate Factorio 2.1.28 profile. Enable GeoEvolution, restart and load the copy. Keep ordinary evolution enabled for other planets. Removing the mod removes its custom nests. Restore the backup to undo the conversion.

## Как играть

1. Сделайте резервную копию. Положите [архив](dist/geo-evolution_0.1.0.zip) без распаковки в каталог mods тестового профиля. Включите GeoEvolution и перезапустите игру. Обычную эволюцию оставьте включённой.
2. В настройках модов для текущей карты выберите сложность. В имени гнезда указан локальный процент. При смене настроек мод повторно проверяет существующие гнёзда. На большой карте возможна пауза.
3. Для отката вернитесь к исходному сохранению. При отключении мода его прототипы и соответствующие гнёзда исчезнут. В сетевой игре всем участникам нужен одинаковый архив.

| Сложность | Старт S | Ресурсы B | Большой радиус M | Предел P |
|---|---:|---:|---:|---:|
| Лёгкая | 0% | 30% | 60% | 100% |
| Средняя | 20% | 50% | 100% | 100% |
| Сложная | 40% | 70% | 90% | 100% |

На M средняя сильнее сложной. Это исходные числа Юрия для плейтеста. На карте без SE по умолчанию M=2400, P=7200. При B=0 мод выбирает 848 или 884 для параметров Rail World. Для конкретной карты можно ввести [замеренное B](docs/actual/results.md). На конечном Наувисе SE при отступе 20% предел P равен 80% радиуса, M=P/3. [Формулы, границы и ограничения](docs/actual/mechanics.md).

Run `python tools/build.py` from the repository root to rebuild the ZIP. Test fixtures never ship. See [test instructions](docs/actual/tests.md).

Based on [Enemy Distance Evolution 0.3.0](https://github.com/matix2267/enemy-distance-evolution/tree/4bc169f9860a01308f484baffd6302d47715f6f9) by Mateusz Gołębiewski (matix2267), [MIT notice](mod/LICENSE-EDE.txt). Adaptations include point sampling, Nauvis-only handling, evolution control, resource settings and the SE curve. Do not install both mods.
