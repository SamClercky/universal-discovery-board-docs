#import "cdj_template.typ": cdj_template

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

*Python voorkennis:*
- `for`/`while`
- `if`/`else if`/`else`
- Lijsten en structs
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
    "assets/rpi-pico-pinout.jpg",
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
Er zijn hier twee belangrijke instellingen die we moeten zetten.
De eerste is de `duty cycle`.
Dit is een waarde tussen 0 en 65536 en geeft weer hoe lang de PWM in een aan staat moet zijn.
De tweede instelling is de frequentie.
Deze gaat bepalen welke noot we gaan horen.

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
}
```

= Game Code Schrijven

Nu heb je genoeg om het spelletje Simon zegt te maken.
We beginnen eerst met de logica om een knop uit te lezen en zowel auditieve als visuele feedback te geven.

== Knop Uitlezen en Feedback

Als eerste gaan we een aantal structuren moeten importeren.
Dus zet bovenaan je bestand de volgende lijnen (als je deze nog niet had geplaatst).

```python
from machine import Pin, PWM
from utime import sleep
from random import randrange
```

We willen nu dat als je een knop indrukt, er een ledje gaat branden en we de buzzer op een gegeven frequentie horen.
We doen dit met de volgende code:
```python
btn = Pin(15, Pin.IN)
led = Pin(16, Pin.OUT)
freq = 659 # MI
# 1 is niet ingedrukt, en 0 is ingedrukt
last_button_state = 1
```

De laatste variabele houdt bij wat de laatst uitgelezen staat van de knop was.
Dit is belangrijk om te weten of er een verandering is.

We gaan ook twee hulpfuncties maken die ons gaan helpen gemakkelijker de buzzer aan en uit te zetten.
```python
buzz = PWM(Pin(21))

def buzzer_start(frequency):
    """Zet de buzzer aan"""
    global buzz
    buzz.duty_u16(int(65536 * 0.2))
    buzz.freq(frequency)

def buzzer_end():
    """Zet de buzzer uit"""
    global buzz
    buzz.duty_u16(int(65536 * 0))
```

Nu zijn we klaar om als er op een knop wordt gedrukt, de buzzer en een ledje aan te laten gaan.

```python
while True:
    curr_value = btn.value()

    # Ga na of de waarde is veranderd
    if last_button_state != curr_value:
        # Waarde is veranderd
        if curr_value == 0:
            # Knop is ingedrukt
            # Start de buzzer
            buzzer_start(freq)
            led.value(1)
        else:
            # Knop is losgelaten
            # Stop de buzzer
            buzzer_end()
            led.value(0)
        # Sla de huidige waarde van de knop op voor later
        last_btn_state = curr_value
```

Als je nu op de knop die met pin 15 is aangekoppeld drukt, gaat de buzzer geluid maken en gaat de led aan.
Als je de knop loslaat, stopt de buzzer en gaat de led uit.

== Meerdere Knoppen Tegelijk

Om nu meerdere knoppen aan te sturen, kunnen we gewoon meer variabelen aanmaken, maar dit wordt snel moeilijk.
Daarom gaan we alle informatie in een lijst met dictionaries steken.
Voor onze drie knoppen zou dit als volgt uitkomen.
```python
btns = [
    {
        "btn": Pin(15, Pin.IN),
        "led": Pin(16, Pin.OUT),
        "freq": 659,
        "last_btn_state": 1,
    },
    {
        "btn": Pin(14, Pin.IN),
        "led": Pin(17, Pin.OUT),
        "freq": 698,
        "last_btn_state": 1,
    },
    {
        "btn": Pin(13, Pin.IN),
        "led": Pin(18, Pin.OUT),
        "freq": 784,
        "last_btn_state": 1,
    },
]
```

Hier hebben we een lijst (alles tussen ```python [...]```) van drie knoppen.
Elk element heeft een dictionary met vier elementen.
Wil je de knop pin van de eerste knop, dan kun je die bereiken via ```python btns[0]["btn"]```.

Onze code is nu als volgt:
```python
while True:
    btn = btns[0] # Pak de eerste knop
    prev_value = btn["last_btn_state"]
    curr_value = btn["btn"].value()

    # Ga na of de waarde is veranderd
    if prev_value != curr_value:
        # Waarde is veranderd
        if curr_value == 0:
            # Knop is ingedrukt
            # Start de buzzer
            buzzer_start(btn["freq"])
            btn["led"].value(1)
        else:
            # Knop is losgelaten
            # Stop de buzzer
            buzzer_end()
            btn["led"].value(0)
        # Sla de huidige waarde van de knop op voor later
        btn["last_btn_state"] = curr_value
```

Om onze code wat overzichtelijker te maken en ook de andere knoppen tegelijk aan te sturen, gaan we de code in de `while`-lus in een functie steken die de huidige knop als parameter meekrijgt.

Onze code ziet er dan als volgt uit:
```python
def handle_btn(btn):
    """Lees een knop uit en zet conditioneel de led en buzzer aan"""
    prev_value = btn["last_btn_state"]
    curr_value = btn["btn"].value()

    # Ga na of de waarde is veranderd
    if prev_value != curr_value:
        # Waarde is veranderd
        if curr_value == 0:
            # Knop is ingedrukt
            # Start de buzzer
            buzzer_start(btn["freq"])
            btn["led"].value(1)
        else:
            # Knop is losgelaten
            # Stop de buzzer
            buzzer_end()
            btn["led"].value(0)
        # Sla de huidige waarde van de knop op voor later
        btn["last_btn_state"] = curr_value

while True:
    # Ga over alle knoppen
    for btn in btns:
        handle_btn(btn)
```

== Muziek Spelen

Om een spel leuker te maken, heb je vaak auditieve feedback.
In ons geval willen we een goed geluidje iedere keer dat de speler iets goeds heeft gedaan en een slecht geluidje iedere keer als de speler een fout maakt.

Hiervoor gaan we de ```python sleep()``` functie gebruiken.
Deze neemt een tijd in seconden waar er wordt geslapen.
Terwijl we in de ```python sleep()``` functie zitten, kunnen we tijdelijk niets doen.

Om gemakkelijk een noot te spelen, gebruiken we volgende hulpfunctie:
```python
def play_tune(freq, led, on_time, off_time):
    buzzer_start(freq)
    led.value(1)
    sleep(on_time)
    buzzer_end()
    led.value(0)
    sleep(off_time)
```

Hier zetten we een frequentie en een led die voor `on_time` seconden aan moet en nadien `off_time` seconden uit moet.

Ik geef hier alvast een twee functies die een goed en slecht deundje spelen.
Als je zelf nog inspiratie hebt, dan kan je altijd zelf nog iets verzinnen!

```python
def play_happy():
    for _ in range(3):
        play_tune(btns[0]["freq"], btns[0]["led"], 0.2, 0.01)
        play_tune(btns[1]["freq"], btns[1]["led"], 0.1, 0.01)
        play_tune(btns[2]["freq"], btns[2]["led"], 0.1, 0.1)

    for _ in range(3):
        play_tune(btns[2]["freq"], btns[2]["led"], 0.3, 0.01)


def play_sad():
    play_tune(btns[2]["freq"], btns[2]["led"], 0.2, 0.1)
    play_tune(btns[1]["freq"], btns[1]["led"], 0.3, 0.1)
    play_tune(btns[2]["freq"], btns[2]["led"], 0.2, 0.1)
    play_tune(btns[0]["freq"], btns[0]["led"], 0.4, 0.1)

    play_tune(500, btns[0]["led"], 0.4, 0.1)
```

In het spelletje Simon zegt, hoor je ook eerst de sequentie die je moet nadoen.
We maken hiervoor ook opnieuw een nieuwe functie:
```python
def play_sequence(sequence):
    for el in sequence:
        freq = btns[el]["freq"]
        led = btns[el]["led"]
        play_tune(freq, led, 0.5, 0.1)
```
De sequentie zijn dan de indices van de knoppen.

== En Nu Alles Samen

Eerst en vooral gaan we onze ```python handle_btn()``` functie moeten aanpassen om mee te geven wanneer een gebruiker de knop los laat.

Onze functie wordt nu:
```python
def handle_btn(btn):
    """Lees een knop uit en zet conditioneel de led en buzzer aan"""
    prev_value = btn["last_btn_state"]
    curr_value = btn["btn"].value()

    # Ga na of de waarde is veranderd
    if prev_value != curr_value:
        # Waarde is veranderd
        if curr_value == 0:
            # Knop is ingedrukt
            # Start de buzzer
            buzzer_start(btn["freq"])
            btn["led"].value(1)
        else:
            # Knop is losgelaten
            # Stop de buzzer
            buzzer_end()
            btn["led"].value(0)
        # Sla de huidige waarde van de knop op voor later
        btn["last_btn_state"] = curr_value

        # NIEUW
        # We zien een verandering en de huidige
        # staat is dat de knop NIET is ingedrukt
        if curr_value == 1:
            return True
    # We hebben niets speciaals gedetecteerd
    return False
```

Als onze ```python handle_btn()``` functie `True` teruggeeft, dan weten we dat de knop net is losgelaten.

We gaan nu een aantal variabelen toevoegen om bij te houden wat de huidige sequentie is en in welke staat het spel zich bevind.
We moeten ook bijhouden welke knoppen de speler al heeft ingedrukt om te kunnen weten of de nieuwe ingedrukt knop wel juist is.

We hebben drie verschillende staten voor het spel:
- `fail`: De speler heeft een fout gemaakt. We resetten het spel en beginnen opnieuw
- `play_sound`: Tot nu toe nog geen fouten. We spelen een goed deundje, kiezen een nieuw element voor de sequentie en spelen deze af
- `user_playing`: We wachten op interactie van de speler. Als er een knop wordt losgelaten, kijken we of deze knop de volgende in de sequentie is. Zo ja, gaan we door, zo nee dan gaan we naar de `fail` staat. Als de volledige sequentie correct is, gaan we naar de `play_sound` staat.

Hier is de code:
```python
sequence = [] # De sequentie die de speler moet volgen
# De knoppen die de speler tot nu toe heeft ingedrukt
user_played_sequence = []
game_state = "play_sound" # De huidige staat van het spel

while True:
    if game_state == "fail":
        # De speler heeft net een fout gemaakt
        play_sad() # We spelen een slecht deundje

        # Herstart het spel
        sequence = []
        user_played_sequence = []
        game_state = "play_sound"

    elif game_state == "play_sound":
        # Hier spelen we de huidige sequentie af
        # We wachten even om duidelijk een verschil 
        # te maken met de vorige staat
        sleep(0.5)

        # We spelen ons goed deundje
        play_happy()

        # We wachten even om duidelijk een verschil 
        # te maken met ons goed deundje
        sleep(0.5)

        # We kiezen willekeurig een nieuwe knop
        # en voegen die toe aan de sequentie
        next_item = randrange(len(btns))
        sequence.append(next_item)

        # We spelen de sequentie
        play_sequence(sequence)

        # We wissen de speler sequentie en gaan
        # over op de speler staat
        user_played_sequence = []
        game_state = "user_playing"

    elif game_state == "user_playing":
        # Nu is het aan de speler om de knoppen in te drukken

        # Variabele om bij te houden welke knop is ingedrukt
        played_btn = None 
        for id, btn in enumerate(btns):
            btn_pressed = handle_btn(btn)
            if btn_pressed:
                played_btn = id

        # Kijk of er een knop is ingedrukt
        if played_btn != None:
            # We hebben een knop ingedrukt

            # Nakijken of de knop correct was
            if sequence[len(user_played_sequence)] == played_btn:
                # Printen naar de console voor feedback
                print("Correct!")
                # En we slaan de juiste knop op
                user_played_sequence.append(played_btn)

                # Als we de volledige sequentie juist hebben
                if len(sequence) == len(user_played_sequence):
                    # Printen we naar de console voor feedback
                    print("Well done - Complete Correct Run")
                    # Gaan we over naar de beloning en een
                    # moeilijkere sequentie
                    game_state = "play_sound"
            else:
                # Oei, we hebben een fout gemaakt,
                # herstart het spel
                game_state = "fail"

```

= Wat Hebben We Geleerd?

- Werken met VSCode
- Aansturen van
  - Knoppen
  - Leds 
  - Buzzer

= Finale Werkende Code

```python
from machine import Pin, PWM
from utime import sleep
from random import randrange

btns = [
    {
        "btn": Pin(15, Pin.IN),
        "led": Pin(16, Pin.OUT),
        "freq": 659,
        "last_btn_state": 1,
    },
    {
        "btn": Pin(14, Pin.IN),
        "led": Pin(17, Pin.OUT),
        "freq": 698,
        "last_btn_state": 1,
    },
    {
        "btn": Pin(13, Pin.IN),
        "led": Pin(18, Pin.OUT),
        "freq": 784,
        "last_btn_state": 1,
    },
]

buzz = PWM(Pin(21))

def buzzer_start(frequency):
    global buzz
    buzz.duty_u16(int(65536 * 0.2))
    buzz.freq(frequency)

def buzzer_end():
    global buzz
    buzz.duty_u16(int(65536 * 0))

def handle_btn(btn):
    prev_value = btn["last_btn_state"]
    curr_value = btn["btn"].value()

    # Ga na of de waarde is veranderd
    if prev_value != curr_value:
        # Waarde is veranderd
        if curr_value == 0:
            buzzer_start(btn["freq"])
            btn["led"].value(1)
        else:
            buzzer_end()
            btn["led"].value(0)
        btn["last_btn_state"] = curr_value

        if curr_value == 1:
            return True
    return False

def play_tune(freq, led, on_time, off_time):
    buzzer_start(freq)
    led.value(1)
    sleep(on_time)
    buzzer_end()
    led.value(0)
    sleep(off_time)

def play_happy():
    for _ in range(3):
        play_tune(btns[0]["freq"], btns[0]["led"], 0.2, 0.01)
        play_tune(btns[1]["freq"], btns[1]["led"], 0.1, 0.01)
        play_tune(btns[2]["freq"], btns[2]["led"], 0.1, 0.1)

    for _ in range(3):
        play_tune(btns[2]["freq"], btns[2]["led"], 0.3, 0.01)

def play_sad():
    play_tune(btns[2]["freq"], btns[2]["led"], 0.2, 0.1)
    play_tune(btns[1]["freq"], btns[1]["led"], 0.3, 0.1)
    play_tune(btns[2]["freq"], btns[2]["led"], 0.2, 0.1)
    play_tune(btns[0]["freq"], btns[0]["led"], 0.4, 0.1)

    play_tune(500, btns[0]["led"], 0.4, 0.1)

def play_sequence(sequence):
    for el in sequence:
        freq = btns[el]["freq"]
        led = btns[el]["led"]
        play_tune(freq, led, 0.5, 0.1)

sequence = []
user_played_sequence = []
game_state = "play_sound"

while True:
    if game_state == "fail":
        play_sad()

        sequence = []
        user_played_sequence = []
        game_state = "play_sound"

    elif game_state == "play_sound":
        sleep(0.5)
        play_happy()
        sleep(0.5)

        next_item = randrange(len(btns))
        sequence.append(next_item)

        play_sequence(sequence)

        user_played_sequence = []
        game_state = "user_playing"

    elif game_state == "user_playing":
        played_btn = None 
        for id, btn in enumerate(btns):
            btn_pressed = handle_btn(btn)
            if btn_pressed:
                played_btn = id

        if played_btn != None:
            if sequence[len(user_played_sequence)] == played_btn:
                print("Correct!")
                user_played_sequence.append(played_btn)

                if len(sequence) == len(user_played_sequence):
                    print("Well done - Complete Correct Run")
                    game_state = "play_sound"
            else:
                game_state = "fail"
```
