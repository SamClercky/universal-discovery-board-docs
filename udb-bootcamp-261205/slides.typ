//#import "@preview/minimal-presentation:0.7.0": *
#import "./theme.typ": project, columns-content

#show: project.with(
  title: "UDB Bootcamp",
  sub-title: "Eerste introductie tot het UDB",
  author: "Andreas (Vilvoorde), Cedric (Meise), Herman (Asse)",
  date: "05/12/2026",
  //logo: image("./fwo_kleur.png"),
  //logo-light: image("./fwo_kleur.png"),
  //cover: image("./assets/coderdojo_logo.png", fit: "contain"),
  //main-color: orange,
  lang: "nl",
)

== Recap UDB

#columns-content[
  - Frustratie met breadboard kitjes
  - Inspiratie vanuit oude elektronica dozen
  - *Doel UDB:*
    - Compact en volledig voor een Dojo
    - Simpel om mee te beginnen
    - Eenvoudig om uit te breiden
][
  #figure(
    image("./assets/experimenteer-doos.png", width: 100%),
    caption: [Velleman Experimenteer Doos]
  )
]

// Spreken over wat het UDB ook al weer was (kort)
// Hoe dat we hier zijn geraakt
// Waar we naar toe willen

= UDB Features

== Features

#figure(
  image("assets/overzicht-render.png"),
  caption: [UDB v2 (preproductie)]
)

== Compatibele MCUs

#columns-content[
**Directe ondersteuning:**
- Raspberry Pico v1 en v2
- ESP32
- Arduino Nano
**Via adapter:**
- Micro:bit
- Arduino Uno
][
  #figure(
    image("../assets/rpi-pico-pinout.jpg"),
    caption: [RP Pico Pinout]
  )
]

== Powerrails

#figure(
  image("assets/b-copper-layer.png"),
  caption: [Back Copper Plane]
)

== LEDs en Knoppen

#columns-content[
  *Doel: Simpel aan te leren, gemakkellijk uit te breiden*

  - Standaard `PULL_UP`
  - VCC en GND omdraaien: `PULL_DOWN`
  - Geen `VccPB1`: MCU `PULL_UP`/`PULL_DOWN`
][
  #figure(
    image("assets/button-1.png"),
    caption: [UDB Knop Schema]
  )
]

== Verschillende LEDs

#columns-content[
  1. Simpele LEDs (x8) om mee te beginnen
  2. Snel uitbreiden naar multi-color LEDs
    - 2x Dubbele LEDs
    - 2x RGB LEDs
  3. Meer controle met 4 neopixels
][
  #figure(
    image("./assets/neopixels.png"),
    caption: [Neopixels]
  )
]

== En Nog Meer LEDs

#columns-content[
  - 7 segment display (met optionele decoder en multiplexing)
  - LCD scherm voor simpele tekst
  - Oled kleuren scherm
][
  #figure(
    image("./assets/segment-display.png", width: 100%),
    caption: [LCD Scherm]
  )
]

== Ook Andere Sensoren/Actuatoren Beschikbaar

- Temperatuur/luchtvochtigheids sensor
- Potentiometers
- Clicky-switches
- Rotary-encoder
- Piezo buzzer

== Nog Niet Genoeg?

#columns-content[
*Expansie mogelijk via:*
- PMOD (Diligent)
- STEMMA/QT (Adafruit, I2C)
][
  #figure(
    image("./assets/stemma-qt.png"),
    caption: [Source: Adafruit STEMMA & STEMMA QT (learn.adafruit.com)]
  )
]

== Nog Enkele Ideëen

#columns-content[
  1. Knoppen in vorm van game console
    - Single player spelletjes mogelijk
    - 1-tegen-1 elk een set aan knoppen
  2. Aanleren van component voor integratie in ander project
  3. Pong spelen op het OLED
  4. Hoger/lager met knoppen/LCD
  5. Bijhouden van een score op het 7-segment display
  6. Muziek spelen via de buzzer
][
  #figure(
    image("assets/overzicht-render.png")
  )
]

= Oefeningen

== Planning

#table(
  columns: (0.3fr, 1fr),
  table.header(
    [Start], [Oefening]
  ),
  [3u00], [Oefening 1: Spelen met LEDs],
  [3u30], [Oefening 2: LEDjes & Schakelaars],
  [4u00], [Oefening 3: Simon Zegt],
  [4u45], [Q&A],
)
