#import "../cdj_template.typ": cdj_template

#set document(title: [Oefening: LEDS EN PUSH BUTTONS])
#show: cdj_template.with()

= Benodigdheden

- UDB v2
- Raspberry Pico H
- Jumper wires

= Aansluiten Push Buttons

#figure(
  image("./assets/button-1.png", width: 40%),
)

#figure(
  image("./assets/connecties.png", width: 40%),
)

= Code

```cpp
#define REDLED 16
#define YELLOWLED 17
#define GREENLED 18
#define WHITELED 19

#define BUTTON1 12
#define BUTTON2 13
#define BUTTON3 14
#define BUTTON4 15

void setup() {
  pinMode(REDLED, OUTPUT);
  pinMode(YELLOWLED, OUTPUT);
  pinMode(GREENLED, OUTPUT);
  pinMode(WHITELED, OUTPUT);

  pinMode(BUTTON1, INPUT);
  pinMode(BUTTON2, INPUT);
  pinMode(BUTTON3, INPUT);
  pinMode(BUTTON4, INPUT);
}

void loop() {
  digitalWrite(REDLED, !digitalRead(BUTTON1));

  digitalWrite(YELLOWLED, !digitalRead(BUTTON4));

  digitalWrite(GREENLED, !digitalRead(BUTTON3));

  digitalWrite(WHITELED, !digitalRead(BUTTON2));
}
```
