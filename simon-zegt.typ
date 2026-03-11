#import "cdj_template.typ": cdj_template

#set document(title: [Simon Zegt])
#show: cdj_template.with()

In deze sessie, gaan we het spelletje 'Simon Zegt' namaken.
Hierin is het de bedoeling dat je een sequentie eerst hoort en dan correct nadoet door in de juiste volgorde de knoppen in te drukken.
Als je een sequentie juist hebt, ga je door naar de volgende ronde waar de vorige sequestie nu met een element langer wordt.
Het spel stopt en herstart als je een fout maakt.

Om het spel iets leuker te maken, is er iedere keer als je iets juist doet een goed muziekje.
Als je een fout maakt en het spel zich dus herstart, dan is er een slecht deuntje.

= Benodigdheden

- Universal Discovery Board
- VSCode met de MicroPython extensie
- Een Raspberry Pico 1 of 2 (geen W nodig)

= VSCode Gebruiken

#lorem(50)

= Bedrading

#lorem(100)

= Een Knop Uitlezen

We gaan eerst simpel beginnen door een knop uit te lezen en daarmee een de buzzer aan te sturen en een ledje te laten branden.

Vooraleer je iets kunt doen, moet je eerst de pins definieren die je gaat gebruiken.
Je doet dit als volgt:
```python
from machine import Pin

# Definieer de knop aan pin 15
knop = Pin(15, Pin.IN)

# Blijf herhalen
while True:
  # We lezen de knop en schrijven naar de console
  print(f"knop: {knop.value()}")
```

Nu we een knop kunnen uitlezen, kunnen we een ledje en een buzzer aansturen.

Het ledje werkt gelijkaardig aan een knop, maar is een output in plaats van een input.
```python
led = Pin(16, Pin.OUT)
led.value(1) # Zet de led aan
led.value(0) # Zet de led uit
```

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

Deze module is kan een pin heel snel aan of uit doen gaan.
Er zijn hier twee belangrijke instellingen die we moeten zetten.
De eerste is de `duty cycle`.
Dit is een waarde tussen 0 en 65536 en geeft weer hoe lang de PWM in een aan staat moet zijn.
De tweede instelling is de frequentie.
Deze gaat bepalen welke noot we gaan horen.

Dus om een buzzer aan te sturen, kunnen we de volgende code gebruiken:
```python
from machine import Pin, PWM
from utime import sleep

buzzer = PWM(Pin(21)) # Activeer PWM op pin 21
buzzer.duty_u16(int(65536*0.2)) # Zet 20% van de tijd aan
buzzer.freq(440) # Zet de frequentie op 440Hz (LA)
sleep(0.5) # Speel toon voor een halve seconde
buzzer.duty_u16(0) # Zet buzzer uit
```

= Wat Hebben We Geleerd?

- Werken met VSCode
- `while`, `for`
- `if`, `elif`, `else`
