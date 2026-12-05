// Smart Blind Stick - Arduino sketch
// All main logic (ultrasonic reading, 100 cm decision, buzzer) is in blind_stick.S
// Keep this file and blind_stick.S in the same sketch folder.

extern "C" {
  void     bs_init(void);   // set up pins + Timer1
  uint16_t bs_step(void);   // measure, decide, beep; returns distance in cm (0xFFFF = no echo)
}

void setup() {
  Serial.begin(9600);
  bs_init();
}

void loop() {
  uint16_t cm = bs_step();          // assembly does the work

  if (cm == 0xFFFF) Serial.println("No obstacle in range");
  else {
    Serial.print("Distance: ");
    Serial.print(cm);
    Serial.println(cm <= 100 ? " cm  -> ALERT" : " cm");
  }
}
