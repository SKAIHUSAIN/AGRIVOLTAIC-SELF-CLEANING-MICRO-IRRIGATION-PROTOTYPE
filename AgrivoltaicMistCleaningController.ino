// Agrivoltaic Mist Cleaning Controller (G7, ECET 303)
// Arduino + IRLZ44N MOSFET + 12V FL-2202 pump
//
// Wiring:
//   D7  -> 220 ohm -> MOSFET Gate (10k from Gate to GND)
//   D2  -> push-button -> GND (internal pull-up, no resistor needed)
//   A0  -> pot middle pin; pot outer pins to 5V and GND
//   Arduino GND -> common ground (MOSFET Source, DC jack -)
//
// Serial Monitor (9600 baud, line ending "Newline"):
//   s     = start a spray now
//   x     = stop spraying
//   a     = turn auto mode on/off
//   d20   = set spray time to 20 seconds (1-120)
//   ?     = show status and commands

const int PUMP_PIN   = 7;
const int BUTTON_PIN = 2;
const int POT_PIN    = A0;

const unsigned long MIN_INTERVAL_MIN = 1;   // pot fully left
const unsigned long MAX_INTERVAL_MIN = 60;  // pot fully right

unsigned long sprayMs = 20000UL;  // default spray time: 20 s
bool autoMode = true;

bool spraying = false;
unsigned long sprayStart = 0;
unsigned long lastCycleEnd = 0;
unsigned long lastPress = 0;
bool lastButton = false;
unsigned int cycleCount = 0;

void pumpOn()  { digitalWrite(PUMP_PIN, HIGH); }
void pumpOff() { digitalWrite(PUMP_PIN, LOW); }

unsigned long readIntervalMs() {
  long total = 0;
  for (int i = 0; i < 8; i++) total += analogRead(POT_PIN);
  int raw = total / 8;
  unsigned long minutes = map(raw, 0, 1023, MIN_INTERVAL_MIN, MAX_INTERVAL_MIN);
  return minutes * 60000UL;
}

void startSpray(const char* reason) {
  if (spraying) {
    Serial.println("Already spraying.");
    return;
  }
  spraying = true;
  sprayStart = millis();
  pumpOn();
  cycleCount++;
  Serial.print("Cycle ");
  Serial.print(cycleCount);
  Serial.print(" START (");
  Serial.print(reason);
  Serial.print("), spray time ");
  Serial.print(sprayMs / 1000);
  Serial.println(" s");
}

void stopSpray(const char* reason) {
  if (!spraying) {
    Serial.println("Pump is already off.");
    return;
  }
  pumpOff();
  spraying = false;
  lastCycleEnd = millis();
  Serial.print("Cycle ");
  Serial.print(cycleCount);
  Serial.print(" END (");
  Serial.print(reason);
  Serial.print("), ran ");
  Serial.print((lastCycleEnd - sprayStart) / 1000.0, 1);
  Serial.println(" s");
  if (autoMode) {
    Serial.print("Next auto spray in ");
    Serial.print(readIntervalMs() / 60000UL);
    Serial.println(" min");
  }
}

void printStatus() {
  Serial.println("---- Status ----");
  Serial.print("Auto mode: ");      Serial.println(autoMode ? "ON" : "OFF");
  Serial.print("Spray time: ");     Serial.print(sprayMs / 1000); Serial.println(" s");
  Serial.print("Pot interval: ");   Serial.print(readIntervalMs() / 60000UL); Serial.println(" min");
  Serial.print("Cycles so far: ");  Serial.println(cycleCount);
  Serial.println("Commands: s = spray, x = stop, a = auto on/off, d20 = 20 s spray, ? = status");
}

void handleSerial() {
  if (!Serial.available()) return;
  String cmd = Serial.readStringUntil('\n');
  cmd.trim();
  if (cmd.length() == 0) return;
  char c = tolower(cmd.charAt(0));

  if (c == 's') {
    startSpray("serial");
  } else if (c == 'x') {
    stopSpray("stopped");
  } else if (c == 'a') {
    autoMode = !autoMode;
    lastCycleEnd = millis();
    Serial.print("Auto mode ");
    Serial.println(autoMode ? "ON" : "OFF");
  } else if (c == 'd') {
    long sec = cmd.substring(1).toInt();  // long: avoids 16-bit int wraparound
    if (sec >= 1 && sec <= 120) {
      sprayMs = (unsigned long)sec * 1000UL;
      Serial.print("Spray time set to ");
      Serial.print(sec);
      Serial.println(" s");
    } else {
      Serial.println("Use d1 to d120 (seconds)");
    }
  } else if (c == '?') {
    printStatus();
  } else {
    Serial.println("Unknown command. Type ? for help.");
  }
}

void setup() {
  pinMode(PUMP_PIN, OUTPUT);
  pumpOff();
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  Serial.begin(9600);
  Serial.setTimeout(50);
  lastButton = (digitalRead(BUTTON_PIN) == LOW);  // no spray if button is held at power-up
  lastCycleEnd = millis();
  Serial.println("Mist controller ready.");
  printStatus();
}

void loop() {
  unsigned long now = millis();

  handleSerial();

  // Button: spray once per press
  bool pressed = (digitalRead(BUTTON_PIN) == LOW);
  if (pressed && !lastButton && now - lastPress > 50) {
    lastPress = now;
    startSpray("button");
  }
  lastButton = pressed;

  // Automatic interval
  if (autoMode && !spraying && now - lastCycleEnd >= readIntervalMs()) {
    startSpray("auto");
  }

  // End spray after sprayMs
  if (spraying && now - sprayStart >= sprayMs) {
    stopSpray("timer");
  }
}