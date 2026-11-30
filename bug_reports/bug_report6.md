# Bug report

## 1. Идентификация

| Поле | Заполнить |
| --- | --- |
| ID и заголовок | BR-07-6: При невалидном/ drop пакете не доставляется событие и/или данные выдаются несмотря на drop (PC-02, PC-07) |
| Автор | Семикин Э.Д. |
| Модуль и вариант | dut_dcp — AXIS Packet Classifier, вариант 07 |
| Среда | Vivado 2026.1.1; Windows 10; FPGA part xc7a200tsbg484-1; симулятор xsim |
| Test ID | T-021 (T-021a: keep-дыра на байтах 36–37 → невалидный заголовок, forced invalid, индекс 4; T-021b: усечение 14 байт → не-IP, default drop) |
| Требование | PC-02: невалидный Version/IHL → невалидный пакет; не-IP → protocol=0, port=0, default. PC-07: событие m_axis_event: tkeep=0xF, tlast=1, бит31 — невалидный заголовок (индекс 4), бит30 — overflow. PC-06: drop=1 → пакет не выдаётся на m_axis_N. |

## 2. Минимальное воспроизведение

1. Сброс, DEFAULT_ACTION (route=1, drop=1, class=0x1F, CONTROL=0x00000001), COMMIT.
2. T-021a: пакет PC-A с keep-дырой на байтах 36–37 (порт отсутствует) и TLAST на втором слове — невалидный заголовок. Ожидать: событие (индекс 4, bit31=1, class/default, route default), данных на выходах нет.
3. T-021b: пакет C_TRUNC14 (14 байт, только Ethernet, EtherType=0x0800) — не-IP, protocol=0, port=0. Ожидать: событие по default, данных нет.
4. Наблюдать m_axis_event (TVALID, TDATA=expected, TKEEP=0xF, TLAST=1) и отсутствие TVALID на m_axis_0…m_axis_3.

Команда/последовательность: сценарий T-021 в p_stim (cfg_default X"00001F01", pkt(2).keep=X"F3FF", last=1, затем C_TRUNC14). Файлы: tb/tb_axis_packet_classifier.vhd, tcl_console_output.txt. Повторяемость: при невалидном/не-IP пакете с default drop — каждый запуск.

## 3. Ожидание и факт

| Поле | Заполнить |
| --- | --- |
| Ожидалось | Событие доставлено (EVENT_TDATA с битом невалидного заголовка/индексом 4, tkeep=0xF, tlast=1); на m_axis_N TVALID=0 (default drop) |
| Получено | T-021a: "unexpected data on m_axis_1" + "TVALID=1 on unselected output" (@25135–25155 ns), "event not delivered" (@27155 ns); T-021b:同样 данных на выходе вместо события |
| Почему это ошибка | Нарушает PC-02/PC-06/PC-07: при невалидном заголовке не генерируется событие, а при default drop данные выдаются на выход (m_axis_1) вместо блокировки. Стимул корректен (заголовок с keep-дырой/усечён, default настроен на drop). |
| Проверка стенда | TB ожидает событие (exp_event_en, exp_event) и отсутствие данных на всех выходах (exp_port=C_NO_PORT); p_monitor/p_idle фиксируют несанкционированные передачи. |
| Локализация | Проявляется при невалидных и не-IP пакетах с default drop (T-021); связан с BR-07-3 (данные на невыбранный выход) и BR-07-7 отсутствует — отдельная проблема генерации события. |

## 4. Временные диаграммы

**Рисунок 1. Контекст сценария.** clk, s_axis невалидный пакет (keep-дыра, TLAST=1), m_axis_event TVALID/TDATA/TKEEP/TLAST, m_axis_0…m_axis_3 TVALID.
Пояснение: после невалидного пакета должен быть один 사건이 m_axis_event (tkeep=0xF, tlast=1, bit31=1) и nessuna передача на m_axis_N.
![](./../screens/bg6-1.png)

**Рисунок 2. Первое нарушение крупным планом.** T-021, t=25135–27155 ns: m_axis_1 TVALID=1 (данные на невыбранный выход) в то время как m_axis_event TVALID=0 (событие не доставлено).
Пояснение: вместо события — несанкционированная выдача данных; при drop-пакете выход должен быть молчалив.
![](./../screens/bg6-2.png)

## 5. Приложения

| Файл | Содержание |
| --- | --- |
| [TB и модель] | tb_axis_packet_classifier.vhd, prepare_packet (exp_event/exp_event_en при invalid/overflow/default drop), p_monitor (проверка события), p_idle |
| [стимулы] | PC-A с keep=X"F3FF" на слове 2 (байты 36–37 absent) + last=1; C_TRUNC14 (14 байт); DEFAULT_ACTION=0x00001F01 (route=1, drop=1, class=0x1F) |
| [лог] | tcl_console_output.txt: T-021 @25135–27155 ns |
| [.wdb и .wcfg] | — |
| [PNG] | screens/bg6-1.png (контекст сценария), screens/bg6-2.png (первое нарушение крупным планом) |

Перед сдачей очно повторить проблему из сохранённого комплекта; согласовать время, значения и Test ID между текстом, логом и диаграммами.
