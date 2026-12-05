# Smart Blind Stick | Obstacle Detection with Buzzer Alert

A low-cost smart walking aid designed to help visually impaired individuals detect obstacles in front of them using an ultrasonic sensor and buzzer alerts.

The project uses **AVR Assembly Language** for its main functionality on the ATmega328P microcontroller (Arduino Uno R3). Arduino C++ is used only for initialization and displaying distance readings on the Serial Monitor.

## Project Overview

The Smart Blind Stick continuously measures the distance between the user and nearby obstacles using an HC-SR04 ultrasonic sensor.

Based on the measured distance, the buzzer provides different warning patterns:

- **Safe Distance:** No buzzer sound when the obstacle is more than 100 cm away.
- **Warning Level:** Slow beeping when an obstacle is between 50 cm and 100 cm.
- **Danger Level:** Fast beeping when an obstacle is less than 50 cm away.

The measured distance is also displayed on the Arduino Serial Monitor.

## Features

- Real-time obstacle detection.
- Ultrasonic distance measurement.
- Two-level buzzer alert system.
- Automatic buzzer control based on distance.
- Serial Monitor output at 9600 baud.
- No-echo handling to prevent the program from getting stuck.
- Main processing logic implemented in AVR Assembly Language.

## Technologies Used

| Component | Technology |
|---|---|
| Microcontroller | ATmega328P |
| Development Board | Arduino Uno R3 |
| Programming Language | AVR Assembly |
| Supporting Language | Arduino C++ |
| Ultrasonic Sensor | HC-SR04 |
| Output Device | Buzzer |
| IDE | Arduino IDE |

## Hardware Components

- Arduino Uno R3
- HC-SR04 Ultrasonic Sensor
- Buzzer
- Breadboard
- Jumper Wires
- USB Cable / Power Supply

## Pin Configuration

| Component | Arduino Pin | AVR Port | Direction |
|---|---|---|---|
| Ultrasonic Trig | D9 | PB1 | Output |
| Ultrasonic Echo | D8 | PB0 | Input |
| Buzzer | D7 | PD7 | Output |

## Buzzer Alert Levels

| Distance | Buzzer Behaviour | Status |
|---|---|---|
| More than 100 cm | OFF | Path Clear |
| 50–100 cm | Slow Beeps (200 ms ON, 200 ms OFF) | Obstacle Ahead |
| Less than 50 cm | Fast Beeps (80 ms ON, 80 ms OFF) | Obstacle Very Close |

## Project Structure

The project consists of two main files placed in the same Arduino sketch folder:

```text
Smart-Blind-Stick/
│
├── blind_stick.ino
├── blind_stick.S
└── README.md
```

**File Description:**

- `blind_stick.ino` – Handles initialization, calls assembly functions, and displays distance readings through the Serial Monitor.
- `blind_stick.S` – Contains the main project logic, including sensor control, distance measurement, timer operations, and buzzer alerts.

## How It Works

1. **Initialization:** The Arduino initializes the Serial Monitor at 9600 baud and calls `bs_init()` to configure the pins and Timer1.
2. **Trigger Pulse:** The assembly function `bs_measure()` sends a 10-microsecond HIGH pulse to the ultrasonic sensor.
3. **Echo Detection:** The program waits for the Echo pin to become HIGH and measures the echo pulse duration using Timer1.
4. **Distance Calculation:** The measured time is converted into distance in centimetres using the formula:

   `Distance = Timer Ticks / 116`

5. **Obstacle Detection:** The `bs_step()` function compares the measured distance against the two warning thresholds.
6. **Buzzer Alert:** The buzzer produces slow or fast beeps depending on the detected distance.
7. **Serial Output:** The measured distance is returned to the C++ code and displayed on the Serial Monitor.

## Assembly Functions

| Function | Description |
|---|---|
| `bs_init()` | Configures sensor and buzzer pins and initializes Timer1. |
| `delay_ms()` | Generates delays using a counting loop. |
| `bs_measure()` | Sends the trigger pulse, measures the echo, and calculates distance. |
| `bs_step()` | Executes one complete measurement and buzzer alert cycle. |

## Assembly Concepts Implemented

This project demonstrates practical use of AVR Assembly concepts:

- Register manipulation and register pairs.
- Direct port control using `SBI` and `CBI`.
- Timer1 configuration and counter reading.
- 16-bit arithmetic using `SUB` and `SBC`.
- Comparisons using `CPI` and `CPC`.
- Conditional branching and loops.
- Assembly and C++ integration.
- AVR function calling conventions.

## How to Run

1. Install the Arduino IDE.
2. Connect the Arduino Uno R3 to your computer.
3. Place `blind_stick.ino` and `blind_stick.S` in the same sketch folder.
4. Connect the HC-SR04 sensor and buzzer according to the pin configuration above.
5. Open the `.ino` file in Arduino IDE.
6. Select **Arduino Uno** as the board and choose the correct COM port.
7. Compile and upload the program.
8. Open the Serial Monitor and set the baud rate to **9600**.
9. Place an object in front of the sensor to observe the distance readings and buzzer alerts.

## Future Improvements

The project can be extended with additional features, such as:

- Adding a vibration motor for silent alerts.
- Adding a water detection sensor.
- Adding a ground-level obstacle detection sensor.
- Designing a compact and lightweight stick-mounted enclosure.
- Improving portability through a rechargeable battery system.

## Learning Outcomes

Through this project, we gained practical experience in:

- AVR Assembly programming.
- Microcontroller register and port manipulation.
- Timer-based operations.
- Ultrasonic sensor interfacing.
- Hardware and software integration.
- Combining Assembly Language with Arduino C++.


---

*Developed as a Computer Organization and Assembly Language (COAL) course project.*
