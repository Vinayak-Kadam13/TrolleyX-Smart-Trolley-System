#include <SPI.h>
#include <MFRC522.h>

#define SS_PIN 21
#define RST_PIN 22

MFRC522 rfid(SS_PIN, RST_PIN);
MFRC522::MIFARE_Key key;

void setup() {
  Serial.begin(115200);
  SPI.begin();
  rfid.PCD_Init();

  // Default key (factory)
  for (byte i = 0; i < 6; i++) {
    key.keyByte[i] = 0xFF;
  }

  Serial.println("Place RFID card to WRITE data...");
}

void loop() {
  if (!rfid.PICC_IsNewCardPresent()) return;
  if (!rfid.PICC_ReadCardSerial()) return;

  Serial.println("Card detected");

  // 🔹 Product Data (CHANGE THIS)
  String productData = "Sugar,65,1.0";

  byte block = 4;   // Data block (safe block)
  byte buffer[16];

  // Clear buffer
  for (int i = 0; i < 16; i++) buffer[i] = ' ';

  // Copy string to buffer
  for (int i = 0; i < productData.length(); i++) {
    buffer[i] = productData[i];
  }

  // Authenticate
  MFRC522::StatusCode status = rfid.PCD_Authenticate(
    MFRC522::PICC_CMD_MF_AUTH_KEY_A,
    block,
    &key,
    &(rfid.uid)
  );

  if (status != MFRC522::STATUS_OK) {
    Serial.println("Authentication failed");
    return;
  }

  // Write data
  status = rfid.MIFARE_Write(block, buffer, 16);
  if (status == MFRC522::STATUS_OK) {
    Serial.println("Data written successfully!");
  } else {
    Serial.println("Write failed");
  }

  rfid.PICC_HaltA();
  rfid.PCD_StopCrypto1();

  delay(2000);
}
