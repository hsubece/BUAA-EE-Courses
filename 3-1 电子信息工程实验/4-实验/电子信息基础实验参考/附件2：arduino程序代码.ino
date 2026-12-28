#include "Wire.h"

int data = 0;
#define MCP4725_ADDR 0x60  

void setup() {
  // put your setup code here, to run once:
  Wire.begin();
 }

void loop() {
  // put your main code here, to run repeatedly:
  float output_voltage = (4096.0 / 6.0 ) * data;
  Wire.beginTransmission(MCP4725_ADDR);
  Wire.write(64); //update the DAC
  Wire.write(int(output_voltage) >> 4); //high 8
  Wire.write(int(output_voltage) << 4); //low 4 
  Wire.endTransmission();

  data = (data + 1) % 7;
}
