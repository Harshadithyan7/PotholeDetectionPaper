// RoadSight - Pothole Anomaly Detection (FOMO-AD)
// Hardware: Seeed XIAO ESP32S3 & Grove Vision AI V2

const int LED_PIN = D1;     
const int BUZZER_PIN = D2;  

// The threshold we established in Edge Impulse
const float ANOMALY_THRESHOLD = 1.2; 

// HardwareSerial for Grove Vision AI V2 communication
// Using RX=D7, TX=D6
HardwareSerial GroveAI(1); 

void setup() {
  Serial.begin(115200);
  
  // Start communication with Grove at 115200 baud
  GroveAI.begin(115200, SERIAL_8N1, D7, D6); 

  pinMode(LED_PIN, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);
  
  digitalWrite(LED_PIN, LOW);
  digitalWrite(BUZZER_PIN, LOW);

  Serial.println("RoadSight ADAS Initialized (Anomaly Detection Mode).");
  Serial.println("Listening for anomaly scores...");
}

void loop() {
  if (GroveAI.available()) {
    String incomingData = GroveAI.readStringUntil('\n');
    incomingData.trim(); 
    
    // Check if the string contains our anomaly score output
    // Edge Impulse usually formats this as something like "Anomaly score: 1.25"
    if (incomingData.indexOf("Anomaly score:") != -1 || incomingData.toFloat() > 0.0) {
      
      // Extract the number from the string
      float currentScore = 0.0;
      if(incomingData.indexOf("Anomaly score:") != -1) {
         int colonIndex = incomingData.indexOf(':');
         currentScore = incomingData.substring(colonIndex + 1).toFloat();
      } else {
         currentScore = incomingData.toFloat(); // Fallback if it just sends raw numbers
      }

      Serial.print("Current Score: ");
      Serial.println(currentScore);

      // --- Trigger Logic ---
      if (currentScore >= ANOMALY_THRESHOLD) {
        Serial.println("⚠️ POTHOLE DETECTED! SLOW DOWN!");
        
        // Fire the alerts
        digitalWrite(LED_PIN, HIGH);
        digitalWrite(BUZZER_PIN, HIGH);
        delay(200); // Short beep/flash
        
      } else {
        // Road is clear
        digitalWrite(LED_PIN, LOW);
        digitalWrite(BUZZER_PIN, LOW);
      }
    }
  }
}