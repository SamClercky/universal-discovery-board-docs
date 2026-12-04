#import "../cdj_template.typ": cdj_template

#set document(title: [Simon Zegt])
#show: cdj_template.with()

In deze sessie, gaan we het spelletje 'Simon Zegt' namaken.
Hierin is het de bedoeling dat je een sequentie eerst hoort en dan correct nadoet door in de juiste volgorde de knoppen in te drukken.
Als je een sequentie juist hebt, ga je door naar de volgende ronde waar de vorige sequestie nu met een element langer wordt.
Het spel stopt en herstart als je een fout maakt.

Om het spel iets leuker te maken, is er iedere keer als je iets juist doet een goed deundje.
Als je een fout maakt en het spel zich dus herstart, dan is er een slecht deuntje.

= Benodigdheden

*Materiaal:*
- Universal Discovery Board
- Arduino IDE
- Een Raspberry Pico 1 of 2 (geen W nodig)

*C++ voorkennis:*
- `for`/`while`
- `if`/`else if`/`else`
- Arrays en structs
- Functies

= Bedrading

//#figure(
//  image(
//    "assets/simon-zegt-pinout.jpg",
//    width: 80%,
//  ),
//  caption: [Pinout van het Simon Zegt Spel]
//)

#figure(
  image(
    "../assets/rpi-pico-pinout.jpg",
    width: 80%,
  ),
  caption: [Raspberry Pico Pinout]
)

Pin connecties:
#table(
  columns: (auto, auto, auto, auto),
  table.header(
    [Beschrijving], [Raspberry Pin], [Connectiepin], [Header blok]
  ),
  [Knop 0], [15], [PB1   ], [Pushbutton right],
  [Knop 1], [14], [PB2   ], [Pushbutton right],
  [Knop 2], [13], [PB3   ], [Pushbutton right],
  [Led 0 ], [16], [Red   ], [Pvccl1          ],
  [Led 1 ], [17], [Yellow], [Pvccl1          ],
  [Led 2 ], [18], [Green ], [Pvccl1          ],
  [Buzzer], [21], [Enable], [Pbuz            ],
)

VCC en GND connecties:
#table(
  columns: (auto, auto, auto, auto),
  table.header(
    [Component], [VCC of GND], [Connectiepin], [Header blok]
  ),
  [Knoppen], [VCC], [Pvccpb1   ], [Pushbutton right],
  [Knoppen], [GND], [Pgndpb1   ], [Pushbutton right],
  [Led 0  ], [GND], [Red       ], [Pgndl1          ],
  [Led 1  ], [GND], [Yellow    ], [Pgndl1          ],
  [Led 2  ], [GND], [Green     ], [Pgndl1          ],
  [Buzzer ], [VCC], [Vcc       ], [Pbuz            ],
  [Buzzer ], [GND], [Gnd       ], [Pbuz            ],
)

= Aansturen van Knoppen, Leds, en de Buzzer

== Een Knop Uitlezen

We gaan eerst simpel beginnen door een knop uit te lezen.

Vooraleer je iets kunt doen, moet je eerst de pins definieren die je gaat gebruiken.
Gezien we de knoppen als inputs gaan gebruiken, moeten we ze eerst configureren als `INPUT`.
In ons geval betekent een HIGH (`1`) dat de knop niet is ingedrukt.
Je doet dit als volgt:
```cpp
constexpr int knop{15};

void setup() {
  pinMode(knop, INPUT);
  Serial.begin(9600);
}

void loop() {
  int value = digitalRead(knop);
  Serial.print("knop: ");
  Serial.println(value);
}
```

Nu we een knop kunnen uitlezen, kunnen we kijken naar hoe een ledje en een buzzer kunnen worden aangestuurd.

Het ledje werkt gelijkaardig aan een knop, maar is een output in plaats van een input.
```cpp
constexpr int led{16};

void setup() {
  pinMode(led, OUTPUT);
}

void loop() {
  digitalWrite(led, HIGH); // Zet de led aan
  digitalWrite(led, LOW);  // Zet de led uit
}
```

== De Buzzer

De buzzer werkt door heel snel een aan/uit signaal te sturen.
Als de frequentie (aantal keer per seconde) van ons aan/uit signaal in een hoorbare frequentie zit, kunnen wij een geluid horen.

#table(
  columns: (auto, auto),
  table.header(
    [Muzieknoot], [Frequentie (Hz)]
  ),
  [LA ], [440],
  [SI ], [494],
  [DO ], [523],
  [RE ], [587],
  [MI ], [659],
  [FA ], [698],
  [SOL], [784],
)

Spijtig genoeg is het heel erg moeilijk om direct in code een snel genoeg signaal te genereren.
Daarom moeten we gebruik maken van de PWM module op de Raspberry Pico.

Deze module kan een pin heel snel aan of uit doen gaan.
De frequentie van dit aan/uit signaal bepaalt welke noot we gaan horen.

Gelukkig doet de Arduino functie `tone()` al het werk voor ons:
zij stelt de PWM module in op de frequentie die we meegeven en stuurt het signaal uit op de pin.
Dus om een buzzer aan te sturen, kunnen we de volgende code gebruiken:
```cpp
constexpr int buzzer{21};

void setup() {
  pinMode(buzzer, OUTPUT);
}

void loop() {
  tone(buzzer, 440); // Zet de frequentie op 440Hz (LA)
  delay(500); // Speel toon voor een halve seconde
  noTone(buzzer);
  delay(500); // Stilte voor een halve seconde
}
```

= Game Code Schrijven

Nu heb je genoeg om het spelletje Simon zegt te maken.
We beginnen eerst met de logica om een knop uit te lezen en zowel auditieve als visuele feedback te geven.

== Knop Uitlezen en Feedback

In een Arduino sketch moeten we zelf niets importeren: alle functies zoals `digitalRead()`, `tone()` en `delay()` zijn standaard beschikbaar.

We willen nu dat als je een knop indrukt, er een ledje gaat branden en we de buzzer op een gegeven frequentie horen.
We doen dit met de volgende code:
```cpp
constexpr int btnPin{15};
constexpr int ledPin{16};
constexpr int freq{659}; // MI
// HIGH is niet ingedrukt, en LOW is ingedrukt
int lastBtnState = HIGH;

void setup() {
  pinMode(btnPin, INPUT);
  pinMode(ledPin, OUTPUT);
}
```

De laatste variabele houdt bij wat de laatst uitgelezen staat van de knop was.
Dit is belangrijk om te weten of er een verandering is.

We gaan ook twee hulpfuncties maken die ons gaan helpen gemakkelijker de buzzer aan en uit te zetten.
```cpp
constexpr int buzzerPin{21};

void buzzerStart(int frequency) {
  // Zet de buzzer aan
  tone(buzzerPin, frequency);
}

void buzzerEnd() {
  // Zet de buzzer uit
  noTone(buzzerPin);
}
```

Nu zijn we klaar om als er op een knop wordt gedrukt, de buzzer en een ledje aan te laten gaan.

```cpp
void loop() {
  int currValue = digitalRead(btnPin);

  // Ga na of de waarde is veranderd
  if (lastBtnState != currValue) {
    // Waarde is veranderd
    if (currValue == LOW) {
      // Knop is ingedrukt
      // Start de buzzer
      buzzerStart(freq);
      digitalWrite(ledPin, HIGH);
    } else {
      // Knop is losgelaten
      // Stop de buzzer
      buzzerEnd();
      digitalWrite(ledPin, LOW);
    }
    // Sla de huidige waarde van de knop op voor later
    lastBtnState = currValue;
  }
}
```

Als je nu op de knop die met pin 15 is aangekoppeld drukt, gaat de buzzer geluid maken en gaat de led aan.
Als je de knop loslaat, stopt de buzzer en gaat de led uit.

== Meerdere Knoppen Tegelijk

Om nu meerdere knoppen aan te sturen, kunnen we gewoon meer variabelen aanmaken, maar dit wordt snel moeilijk.
Daarom gaan we alle informatie in een array met structs steken.
Voor onze drie knoppen zou dit als volgt uitkomen.
```cpp
constexpr int NUM_BTNS{3};

struct Button {
  int btnPin;
  int ledPin;
  int freq;
  int lastBtnState; // 1 = niet ingedrukt, 0 = ingedrukt
};

Button btns[NUM_BTNS] = {
  {15, 16, 659, 1},  // MI
  {14, 17, 698, 1},  // FA
  {13, 18, 784, 1},  // SOL
};
```

Hier hebben we een array van drie knoppen.
Elk element is een struct met vier velden.
Wil je de knop pin van de eerste knop, dan kun je die bereiken via ```cpp btns[0].btnPin```.

Onze code is nu als volgt:
```cpp
void loop() {
  Button &btn = btns[0]; // Pak de eerste knop
  int prevValue = btn.lastBtnState;
  int currValue = digitalRead(btn.btnPin);

  // Ga na of de waarde is veranderd
  if (prevValue != currValue) {
    // Waarde is veranderd
    if (currValue == LOW) {
      // Knop is ingedrukt
      // Start de buzzer
      buzzerStart(btn.freq);
      digitalWrite(btn.ledPin, HIGH);
    } else {
      // Knop is losgelaten
      // Stop de buzzer
      buzzerEnd();
      digitalWrite(btn.ledPin, LOW);
    }
    // Sla de huidige waarde van de knop op voor later
    btn.lastBtnState = currValue;
  }
}
```

Het `&`-teken zorgt ervoor dat `btn` een verwijzing is naar het element in de array.
Zo slaan we de nieuwe waarde van `lastBtnState` op in de array zelf, en niet in een kopie.

Om onze code wat overzichtelijker te maken en ook de andere knoppen tegelijk aan te sturen, gaan we de code in de `loop`-lus in een functie steken die de huidige knop als parameter meekrijgt.

Onze code ziet er dan als volgt uit:
```cpp
void handleBtn(Button &btn) {
  // Lees een knop uit en zet conditioneel de led en buzzer aan
  int prevValue = btn.lastBtnState;
  int currValue = digitalRead(btn.btnPin);

  // Ga na of de waarde is veranderd
  if (prevValue != currValue) {
    // Waarde is veranderd
    if (currValue == LOW) {
      // Knop is ingedrukt
      // Start de buzzer
      buzzerStart(btn.freq);
      digitalWrite(btn.ledPin, HIGH);
    } else {
      // Knop is losgelaten
      // Stop de buzzer
      buzzerEnd();
      digitalWrite(btn.ledPin, LOW);
    }
    // Sla de huidige waarde van de knop op voor later
    btn.lastBtnState = currValue;
  }
}

void loop() {
  // Ga over alle knoppen
  for (Button &btn : btns) {
    handleBtn(btn);
  }
}
```

== Muziek Spelen

Om het spel leuker te maken, gaan we nu auditieve feedback toevoegen.
In ons geval willen we een goed geluidje iedere keer dat de speler iets goeds heeft gedaan en een slecht geluidje iedere keer als de speler een fout maakt.

Hiervoor gaan we de ```cpp delay()``` functie gebruiken.
Deze neemt een tijd in milliseconden waar er wordt gewacht.

Om gemakkelijk een noot in te spelen, gebruiken we de volgende hulpfunctie:
```cpp
void playTune(int freq, int led, int onTime, int offTime) {
  // Led en buzzer aan
  digitalWrite(led, HIGH);
  buzzerStart(freq);
  delay(onTime);

  // Led en buzzer uit
  digitalWrite(led, LOW);
  buzzerEnd();
  delay(offTime);
}
```

Hier zetten we een frequentie en een led die voor `onTime` milliseconden aan moet en nadien `offTime` milliseconden uit moet.

Ik geef hier alvast twee functies die een goed en slecht deundje spelen.
Als je zelf nog inspiratie hebt, dan kan je altijd zelf nog iets verzinnen!

```cpp
void playHappy() {
  for (int i = 0; i < 3; i++) {
    playTune(btns[0].freq, btns[0].ledPin, 200, 10);
    playTune(btns[1].freq, btns[1].ledPin, 100, 10);
    playTune(btns[2].freq, btns[2].ledPin, 100, 100);
  }

  for (int i = 0; i < 3; i++) {
    playTune(btns[2].freq, btns[2].ledPin, 300, 10);
  }
}


void playSad() {
  playTune(btns[2].freq, btns[2].ledPin, 200, 100);
  playTune(btns[1].freq, btns[1].ledPin, 300, 100);
  playTune(btns[2].freq, btns[2].ledPin, 200, 100);
  playTune(btns[0].freq, btns[0].ledPin, 400, 100);

  playTune(500, btns[0].ledPin, 400, 100);
}
```

Als bonus kunnen we ook een winnaars-deuntje toevoegen dat speelt wanneer de speler de volledige sequentie (zie verder) juist heeft nagespeeld:
```cpp
void playWin() {
  // Triomfantelijke opgaande reeks
  playTune(btns[0].freq, btns[0].ledPin, 150, 50);
  playTune(btns[1].freq, btns[1].ledPin, 150, 50);
  playTune(btns[2].freq, btns[2].ledPin, 150, 50);
  playTune(880, btns[0].ledPin, 300, 50);   // LA (hoger octaaf)
  playTune(1047, btns[1].ledPin, 300, 50);  // DO (hoger octaaf)
  playTune(1319, btns[2].ledPin, 500, 100); // MI (hoger octaaf)
}
```

In het spelletje Simon zegt, hoor je ook eerst de sequentie die je moet nadoen.
We maken hiervoor ook opnieuw een nieuwe functie:
```cpp
void playSequence(const int *seq, int len) {
  for (int i = 0; i < len; i++) {
    playTune(btns[seq[i]].freq, btns[seq[i]].ledPin, 500, 100);
  }
}
```
De sequentie (lijst) bevat dan de indices van de knoppen.

== En Nu Alles Samen

Eerst gaan we onze ```cpp handleBtn()``` functie moeten aanpassen om mee te geven wanneer een gebruiker de knop los laat.

Onze functie wordt nu:
```cpp
bool handleBtn(Button &btn) {
  // Lees een knop uit en zet conditioneel de led en buzzer aan
  int prevValue = btn.lastBtnState;
  int currValue = digitalRead(btn.btnPin);

  // Ga na of de waarde is veranderd
  if (prevValue != currValue) {
    // Waarde is veranderd
    if (currValue == LOW) {
      // Knop is ingedrukt
      // Start de buzzer
      buzzerStart(btn.freq);
      digitalWrite(btn.ledPin, HIGH);
    } else {
      // Knop is losgelaten
      // Stop de buzzer
      buzzerEnd();
      digitalWrite(btn.ledPin, LOW);
    }
    // Sla de huidige waarde van de knop op voor later
    btn.lastBtnState = currValue;

    // NIEUW
    // We zien een verandering en de huidige
    // staat is dat de knop NIET is ingedrukt
    if (currValue == HIGH) {
      return true;
    }
  }
  // We hebben niets speciaals gedetecteerd
  return false;
}
```

Als onze ```cpp handleBtn()``` functie `true` teruggeeft, dan weten we dat de knop net is losgelaten.

We gaan nu een aantal variabelen toevoegen om bij te houden wat de huidige sequentie is en in welke staat het spel zich bevind.
We moeten ook bijhouden welke knoppen de speler al heeft ingedrukt om te kunnen weten of de nieuwe ingedrukt knop wel juist is.
Omdat een array een vaste grootte heeft, werken we met een aparte teller die bijhoudt hoeveel elementen de sequentie al bevat.

We hebben drie verschillende staten voor het spel:
- `Fail`: De speler heeft een fout gemaakt. We resetten het spel en beginnen opnieuw
- `PlaySound`: Tot nu toe nog geen fouten. We spelen een goed deundje, kiezen een nieuw element voor de sequentie en spelen deze af
- `UserPlaying`: We wachten op interactie van de speler. Als er een knop wordt losgelaten, kijken we of deze knop de volgende in de sequentie is. Zo ja, gaan we door, zo nee dan gaan we naar de `Fail` staat. Als de volledige sequentie correct is, gaan we naar de `PlaySound` staat.

Hier is de code:
```cpp
constexpr int MAX_SEQUENCE{32};

// De sequentie die de speler moet volgen
int sequence[MAX_SEQUENCE];
int sequenceLen = 0;
// De knoppen die de speler tot nu toe heeft ingedrukt
int userPlayedSequence[MAX_SEQUENCE];
int userPlayedLen = 0;

enum GameState { Fail, PlaySound, UserPlaying };
GameState gameState = PlaySound; // De huidige staat van het spel

void loop() {
  switch (gameState) {
    case Fail:
      // De speler heeft net een fout gemaakt
      playSad(); // We spelen een slecht deuntje

      // Herstart het spel
      sequenceLen = 0;
      userPlayedLen = 0;
      gameState = PlaySound;
      break;

    case PlaySound: {
      // Hier spelen we de huidige sequentie af
      // We wachten even om duidelijk een verschil
      // te maken met de vorige staat
      delay(500);

      // We spelen ons goed deuntje
      playHappy();

      // We wachten even om duidelijk een verschil
      // te maken met ons goed deuntje
      delay(500);

      // We kiezen willekeurig een nieuwe knop
      // en voegen die toe aan de sequentie
      // (alleen als er nog plaats is in de array)
      if (sequenceLen < MAX_SEQUENCE) {
        sequence[sequenceLen] = random(NUM_BTNS);
        sequenceLen++;
      }

      // We spelen de sequentie
      playSequence(sequence, sequenceLen);

      // We wissen de speler sequentie en gaan
      // over op de speler staat
      userPlayedLen = 0;
      gameState = UserPlaying;
      break;
    }

    case UserPlaying: {
      // Nu is het aan de speler om de knoppen in te drukken

      // Variabele om bij te houden welke knop is ingedrukt
      int playedBtn = -1;
      for (int id = 0; id < NUM_BTNS; id++) {
        bool btnPressed = handleBtn(btns[id]);
        if (btnPressed) {
          playedBtn = id;
        }
      }

      // Kijk of er een knop is ingedrukt
      if (playedBtn != -1) {
        // We hebben een knop ingedrukt

        // Nakijken of de knop correct was
        if (sequence[userPlayedLen] == playedBtn) {
          // Printen naar de console voor feedback
          Serial.println("Correct!");
          // En we slaan de juiste knop op
          userPlayedSequence[userPlayedLen] = playedBtn;
          userPlayedLen++;

          // Als we de volledige sequentie juist hebben
          if (sequenceLen == userPlayedLen) {
            // Printen we naar de console voor feedback
            Serial.println("Goed gedaan!");

            // Volledige array gehaald? Dan is het spel gewonnen
            if (sequenceLen == MAX_SEQUENCE) {
              Serial.println("Je hebt gewonnen!");
              playWin();

              // Herstart het spel
              sequenceLen = 0;
              userPlayedLen = 0;
            }

            // Gaan we over naar de beloning en een
            // moeilijkere sequentie
            gameState = PlaySound;
          }
        } else {
          // Oei, we hebben een fout gemaakt,
          // herstart het spel
          gameState = Fail;
        }
      }
      break;
    }
  }
}
```

In plaats van een `if`/`else if`-keten gebruiken we hier een `switch` op de huidige staat van het spel; dat is de gebruikelijke manier in C++ om tussen vaste staten te kiezen.

= Wat Hebben We Geleerd?

- Werken met de Arduino IDE
- Aansturen van
  - Knoppen
  - Leds
  - Buzzer

= Finale Werkende Code

```cpp
constexpr int BUZZER{21};
constexpr int NUM_BTNS{3};
constexpr int MAX_SEQUENCE{32};

struct Button {
  int btnPin;
  int ledPin;
  int freq;
  int lastBtnState;  // 1 = niet ingedrukt, 0 = ingedrukt
};

Button btns[NUM_BTNS] = {
  {15, 16, 659, 1},  // MI
  {14, 17, 698, 1},  // FA
  {13, 18, 784, 1},  // SOL
};

enum GameState { Fail, PlaySound, UserPlaying };
GameState gameState = PlaySound;

// De sequentie die de speler moet volgen
int sequence[MAX_SEQUENCE];
int sequenceLen = 0;
// De knoppen die de speler tot nu toe heeft ingedrukt
int userPlayedSequence[MAX_SEQUENCE];
int userPlayedLen = 0;

void setup() {
  Serial.begin(9600);

  for (int i = 0; i < NUM_BTNS; i++) {
    pinMode(btns[i].btnPin, INPUT);  // 1 = niet ingedrukt, 0 = ingedrukt (pull-up zit op het board)
    pinMode(btns[i].ledPin, OUTPUT);
  }
  pinMode(BUZZER, OUTPUT);

  randomSeed(micros());
}

void buzzerStart(int frequency) {
  tone(BUZZER, frequency);
}

void buzzerEnd() {
  noTone(BUZZER);
}

// Lees een knop uit en zet conditioneel de led en buzzer aan.
// Geeft true terug als de knop net is losgelaten.
bool handleBtn(Button &btn) {
  int prevValue = btn.lastBtnState;
  int currValue = digitalRead(btn.btnPin);

  // Ga na of de waarde is veranderd
  if (prevValue != currValue) {
    if (currValue == LOW) {
      // Knop is ingedrukt
      buzzerStart(btn.freq);
      digitalWrite(btn.ledPin, HIGH);
    } else {
      // Knop is losgelaten
      buzzerEnd();
      digitalWrite(btn.ledPin, LOW);
    }
    btn.lastBtnState = currValue;

    // We zien een verandering en de huidige staat is
    // dat de knop NIET is ingedrukt
    if (currValue == HIGH) {
      return true;
    }
  }
  return false;
}

void playTune(int freq, int led, unsigned long onTimeMs, unsigned long offTimeMs) {
  buzzerStart(freq);
  digitalWrite(led, HIGH);
  delay(onTimeMs);
  buzzerEnd();
  digitalWrite(led, LOW);
  delay(offTimeMs);
}

void playHappy() {
  for (int i = 0; i < 3; i++) {
    playTune(btns[0].freq, btns[0].ledPin, 200, 10);
    playTune(btns[1].freq, btns[1].ledPin, 100, 10);
    playTune(btns[2].freq, btns[2].ledPin, 100, 100);
  }

  for (int i = 0; i < 3; i++) {
    playTune(btns[2].freq, btns[2].ledPin, 300, 10);
  }
}

void playSad() {
  playTune(btns[2].freq, btns[2].ledPin, 200, 100);
  playTune(btns[1].freq, btns[1].ledPin, 300, 100);
  playTune(btns[2].freq, btns[2].ledPin, 200, 100);
  playTune(btns[0].freq, btns[0].ledPin, 400, 100);

  playTune(500, btns[0].ledPin, 400, 100);
}

void playWin() {
  // Triomfantelijke opgaande reeks
  playTune(btns[0].freq, btns[0].ledPin, 150, 50);
  playTune(btns[1].freq, btns[1].ledPin, 150, 50);
  playTune(btns[2].freq, btns[2].ledPin, 150, 50);
  playTune(880, btns[0].ledPin, 300, 50);   // LA (hoger octaaf)
  playTune(1047, btns[1].ledPin, 300, 50);  // DO (hoger octaaf)
  playTune(1319, btns[2].ledPin, 500, 100); // MI (hoger octaaf)
}

void playSequence(const int *seq, int len) {
  for (int i = 0; i < len; i++) {
    playTune(btns[seq[i]].freq, btns[seq[i]].ledPin, 500, 100);
  }
}

void loop() {
  switch (gameState) {
    case Fail:
      // De speler heeft net een fout gemaakt
      playSad();  // We spelen een slecht deuntje

      // Herstart het spel
      sequenceLen = 0;
      userPlayedLen = 0;
      gameState = PlaySound;
      break;

    case PlaySound: {
      // We wachten even om duidelijk een verschil te maken
      // met de vorige staat
      delay(500);

      // We spelen ons goed deuntje
      playHappy();

      // We wachten even om duidelijk een verschil te maken
      // met ons goed deuntje
      delay(500);

      // We kiezen willekeurig een nieuwe knop en voegen die toe
      // (alleen als er nog plaats is in de array)
      if (sequenceLen < MAX_SEQUENCE) {
        sequence[sequenceLen] = random(NUM_BTNS);
        sequenceLen++;
      }

      // We spelen de sequentie
      playSequence(sequence, sequenceLen);

      // We wissen de speler-sequentie en gaan over op de speler-staat
      userPlayedLen = 0;
      gameState = UserPlaying;
      break;
    }

    case UserPlaying: {
      // Nu is het aan de speler om de knoppen in te drukken

      // Variabele om bij te houden welke knop is ingedrukt
      int playedBtn = -1;
      for (int id = 0; id < NUM_BTNS; id++) {
        if (handleBtn(btns[id])) {
          playedBtn = id;
        }
      }

      // Kijk of er een knop is ingedrukt (net losgelaten)
      if (playedBtn != -1) {
        // Nakijken of de knop correct was
        if (sequence[userPlayedLen] == playedBtn) {
          // Printen naar de console voor feedback
          Serial.println("Correct!");
          // En we slaan de juiste knop op
          userPlayedSequence[userPlayedLen] = playedBtn;
          userPlayedLen++;

          // Als we de volledige sequentie juist hebben
          if (sequenceLen == userPlayedLen) {
            Serial.println("Goed gedaan!");

            // Volledige array gehaald? Dan is het spel gewonnen
            if (sequenceLen == MAX_SEQUENCE) {
              Serial.println("Je hebt gewonnen!");
              playWin();

              // Herstart het spel
              sequenceLen = 0;
              userPlayedLen = 0;
            }

            gameState = PlaySound;
          }
        } else {
          // Oei, we hebben een fout gemaakt, herstart het spel
          gameState = Fail;
        }
      }
      break;
    }
  }
}
```
