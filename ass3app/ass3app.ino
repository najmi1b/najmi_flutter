#include <IOXhop_FirebaseESP32.h>
#include <WiFi.h>
#include <DHT.h>

#define FIREBASE_HOST "assessment3-1cb6b-default-rtdb.asia-southeast1.firebasedatabase.app"
#define FIREBASE_AUTH "VCigDdb3aap3K4zEDEDgBgGNtPOr9KyqVDZ6UWAn"

// WiFi Credentials
#define WIFI_SSID "tehbengkaw"
#define WIFI_PASSWORD "najmi5434"

// Pin Assignments
#define DHTPIN 4
#define TRIG_PIN 5
#define ECHO_PIN 18
#define LDR_PIN 1
#define LED_PIN 2
#define BUZZER_PIN 19

DHT dht(DHTPIN, DHT11);
int lastValidDistance = 0;

void setup() {
  Serial.begin(115200);
  pinMode(TRIG_PIN, OUTPUT); 
  pinMode(ECHO_PIN, INPUT);
  pinMode(LED_PIN, OUTPUT); 
  pinMode(BUZZER_PIN, OUTPUT);
  
  dht.begin();
  
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting to WiFi");
  while(WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nWiFi Connected!");
  
  Firebase.begin(FIREBASE_HOST, FIREBASE_AUTH);
}

void loop() {
  // 1. Reading Sensors
  float t = dht.readTemperature();
  float h = dht.readHumidity();
  int lightVal = analogRead(LDR_PIN);
  
  // 2. Ultrasonic distance calculation
  digitalWrite(TRIG_PIN, LOW); 
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH); 
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);
  
  long duration = pulseIn(ECHO_PIN, HIGH, 30000);
  int measuredDistance = duration > 0 ? duration * 0.034 / 2 : -1;
  bool isValidDistance = measuredDistance > 0 && measuredDistance <= 400;
  int distance = isValidDistance ? measuredDistance : lastValidDistance;
  if (isValidDistance) {
    lastValidDistance = measuredDistance;
  }
  bool isDanger = (distance > 0 && distance <= 5);

  // 3. Automated Danger Logic (<=5cm)
  // Do not overwrite relayStatus here so app button still controls buzzer in safe mode.
  if (isDanger) {
    Serial.println("!!! DANGER: OBJECT DETECTED !!!");
  }

  // 4. Update Firebase with Sensor Data
  if (!isnan(t) && !isnan(h)) {
    Firebase.setFloat("sensor_data/temp", t);
    Firebase.setFloat("sensor_data/hum", h);
  }
  Firebase.setInt("sensor_data/dist", distance);
  Firebase.setInt("sensor_data/light", lightVal);
  Firebase.setBool("sensor_data/danger", isDanger);

  // 5. Control Actuators from Firebase
  // LED is app-controlled. Buzzer is forced on in danger, otherwise follows button.
  bool ledState = Firebase.getBool("sensor_data/Actuator/ledStatus");
  bool buzzerState = Firebase.getBool("sensor_data/Actuator/relayStatus");

  digitalWrite(LED_PIN, ledState ? HIGH : LOW);
  
  if (isDanger) {
    tone(BUZZER_PIN, 1500); // Danger tone override
  } else if (buzzerState) {
    tone(BUZZER_PIN, 1000); // Manual/app tone
  } else {
    noTone(BUZZER_PIN);
  }
  
  // Debug output
  Serial.print("Temp: "); Serial.print(t);
  Serial.print(" | Dist: "); Serial.println(distance);
  
  delay(1000); // 1-second update interval for faster first detection
}