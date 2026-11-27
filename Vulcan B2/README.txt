Vulcan B2 - AI aircraft for DCS World
=====================================

Version 1.0 (release candidate). Avro Vulcan B.2 for the Mission Editor.
Computer-controlled only: there is no cockpit and it cannot be flown by a
player. Credits and licence notes: CREDITS.txt.

Tested on DCS World 2.9.32.30490 (Windows, single player and hosted
missions). Other versions are untested.

Installation
1. Close DCS.
2. Copy the "Vulcan B2" folder into:
     %USERPROFILE%\Saved Games\DCS\Mods\aircraft\
   Create the Mods\aircraft folders if they do not exist. If an older
   Vulcan B2 is already there, delete it first, then copy the new one in.
   (If you use a DCS.openbeta folder, use Saved Games\DCS.openbeta instead.)
3. Start DCS.
4. In the Mission Editor, add an aircraft group and pick "Vulcan B2"
   (available under any country).
Uninstall: close DCS and delete the "Vulcan B2" folder from Mods\aircraft.
Missions that use the Vulcan will not load it afterwards.

Mission setup
- Cruise: set waypoint speed to about 350 kt TAS. Much higher speeds burn fuel
  fast and approach the Mach limit at height; much lower speeds give a
  nose-high, slow cruise.
- Flights of up to 4 aircraft.
- Performance measured in the in-sim test suite (27 Nov 2026):
    408 kt TAS at 500 ft
    341 kt TAS cruise at 20,000 ft
    505 kt TAS at 40,000 ft
    ceiling about 56,000 ft
- Weights: empty 105,000 lb; internal fuel 74,000 lb; maximum take-off
  204,000 lb (rated); overload limit 250,000 lb.
- Callsigns: the stock DCS callsign list plus Ascot (UK). Missions saved
  with the prerelease callsigns (Vulcan, Blackbuck, Scampton, Waddington)
  show no callsign; pick a new one in the Mission Editor.

Liveries
- standard (default), XH558 and XM607 Black Buck. Pick them in the
  Mission Editor livery list; they work under any country.

Loadouts (bomb bay: 21 x 1000 lb)
1. Black Buck: 21 x 1000 lb
2. 14 x 1000 lb (outer rows)
3. 7 x 1000 lb (centre row)
4. Runway low level: 14 x 1000 lb retarded
5. 21 x 1000 lb + ALQ-131 ECM pod + 2 AGM-45 Shrike
6. SEAD: 4 x AGM-45 Shrike (twin rail on each wing pylon)
7. Ferry: clean
- Wing stations: ALQ-131 ECM pod, AGM-45 Shrike (single or twin per pylon).
- Chaff and flares are fitted (tail-cone dispensers: 1850 chaff, 264
  flares). The AI releases them under SAM and fighter attack (tested).
- For a full-load drop use the Carpet Bombing task (see known issues).

Damage and wreck
- Multi-cell damage model: wings, elevons, fin, engines, bomb bay, nose and
  landing gear can be damaged or lost. A destroyed aircraft leaves a wreck
  and debris (wing sections, elevons and fin).

Air-to-air refuelling
- Receives fuel by probe from a drogue tanker (for example the Victor K2 mod,
  KC-135 MPRS or S-3B tanker). Tested: about 24,000 lb taken from a Victor K2.

Known issues
- Gear and wheel damage shown while parked can clear after a second or so;
  this is DCS behaviour for gear-down aircraft on the ground.
- Point Bombing and Attack Unit tasks drop one bomb per pass, as the stock
  B-52H does in the same test. Use Carpet Bombing to drop the full load in
  one pass.
- AGM-45 Shrike falls short of a Kub radar when fired from about 20,000 ft,
  9.6-10.9 nm out; the stock F-4E does the same. This is DCS Shrike
  guidance, not a Vulcan fault.