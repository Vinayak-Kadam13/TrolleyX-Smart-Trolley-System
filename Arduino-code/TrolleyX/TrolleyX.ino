#include <WiFi.h>
#include <SPI.h>
#include <MFRC522.h>
#include <Firebase_ESP_Client.h>
#include "HX711.h"

/* ---------------- WIFI & FIREBASE ---------------- */
#define WIFI_NAME "WIFI_NAME"
#define WIFI_PASSWORD "WIFI_PASSWD"
#define API_KEY "API KEY OF YOUR DATABASE"
#define DATABASE_URL "DATABASE_URL"

/* ---------------- RFID ---------------- */
#define SDA 21
#define RST 22
MFRC522 rfid(SDA, RST);
MFRC522::MIFARE_Key key;

/* ---------------- LOADCELL ---------------- */
#define HX_DT 4
#define HX_SCK 5
HX711 scale;
float calibration_factor = "CALIBRATION_FACTOR";
float lastWeight = -1;

/* ---------------- FIREBASE ---------------- */
FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

void tokenStatusCallback(TokenInfo info) {
  Serial.printf("Token status: %s\n",
    info.status == token_status_ready ? "READY" : "NOT READY");
}

void setup() {
  Serial.begin(115200);

  /* -------- WIFI -------- */
  WiFi.begin(WIFI_NAME, WIFI_PASSWORD);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nWiFi Connected");

  /* -------- FIREBASE -------- */
  config.api_key = API_KEY;
  config.database_url = DATABASE_URL;
  config.token_status_callback = tokenStatusCallback;

  Firebase.signUp(&config, &auth, "", "");
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);

  while (!Firebase.ready()) delay(100);
  Serial.println("Firebase Ready");

  /* -------- RFID -------- */
  SPI.begin();
  rfid.PCD_Init();
  for (byte i = 0; i < 6; i++) key.keyByte[i] = 0xFF;

  /* -------- LOADCELL -------- */
  scale.begin(HX_DT, HX_SCK);
  scale.set_scale(calibration_factor);
  scale.tare();

  Serial.println("System Ready");
}

void loop() {

  /* -------- TOTAL TROLLEY WEIGHT -------- */
  float currentWeight = scale.get_units(1);
  if (currentWeight < 0) currentWeight = 0;
  currentWeight = round(currentWeight * 10) / 10.0;

  if (currentWeight != lastWeight) 
  {
    lastWeight = currentWeight;
    Firebase.RTDB.setFloat(&fbdo,"/trolley1/TotalWeight",currentWeight);
    Serial.print("Total Weight: ");
    Serial.print(currentWeight, 1);
    Serial.println(" kg");
  }

  /* -------- RFID -------- */
  if (!rfid.PICC_IsNewCardPresent()) return;
  if (!rfid.PICC_ReadCardSerial()) return;

  String rfidUID = "";
  for (byte i = 0; i < rfid.uid.size; i++) {
    rfidUID += String(rfid.uid.uidByte[i], HEX);
  }
  rfidUID.toUpperCase();

  byte block = 4;
  byte buffer[18];
  byte size = sizeof(buffer);

  if (rfid.PCD_Authenticate(
        MFRC522::PICC_CMD_MF_AUTH_KEY_A,
        block, &key, &(rfid.uid)) != MFRC522::STATUS_OK) return;

  if (rfid.MIFARE_Read(block, buffer, &size) != MFRC522::STATUS_OK) return;

  /* -------- RFID DATA -------- */
  String data = "";
  for (byte i = 0; i < 16; i++) {
    if (buffer[i] != ' ') data += (char)buffer[i];
  }

  int c1 = data.indexOf(',');
  int c2 = data.indexOf(',', c1 + 1);
  if (c1 < 0 || c2 < 0) return;

  String name = data.substring(0, c1);
  float price = data.substring(c1 + 1, c2).toFloat();
  float weight = data.substring(c2 + 1).toFloat();

  /* -------- SEND PRODUCT DATA -------- */
  String path = "/trolley1/items/" + rfidUID;
  Firebase.RTDB.setString(&fbdo, path + "/name", name);
  Firebase.RTDB.setFloat(&fbdo, path + "/price", price);
  Firebase.RTDB.setFloat(&fbdo, path + "/weight", weight);

  Serial.println("Product Added:");
  Serial.println(name);

  rfid.PICC_HaltA();
  rfid.PCD_StopCrypto1();
  delay(1500);
}