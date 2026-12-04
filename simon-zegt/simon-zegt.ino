// Simon Zegt — Arduino sketch (Raspberry Pico)
// Pins: Knop0=15, Knop1=14, Knop2=13, Led0=16, Led1=17, Led2=18, Buzzer=21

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
    pinMode(btns[i].btnPin, INPUT);  // 1 = niet ingedrukt, 0 = ingedrukt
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
            Serial.println("Well done - Complete Correct Run");

            // Volledige array gehaald? Dan is het spel gewonnen
            if (sequenceLen == MAX_SEQUENCE) {
              Serial.println("You win!");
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
