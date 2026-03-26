# Test scénáře (Roblox Studio)

1. **Nový hráč**
   - Spusť hru bez existujícího DataStore záznamu.
   - Ověř `Clicks=0`, `Rebirths=0`, `AutoClickLevel=0`.
   - Klikni tlačítko `Click` a ověř nárůst kliků.

2. **Návrat hráče**
   - Získej clicky, udělej rebirth, opusť server.
   - Znovu se připoj se stejným účtem.
   - Ověř, že se načetly stejné hodnoty.

3. **Odchod během autosave intervalu**
   - Připoj hráče a změň data.
   - Odpoj se před dalším periodickým autosave.
   - Ověř, že `PlayerRemoving` uložil aktuální stav.

4. **Více hráčů současně**
   - Připoj minimálně 2 hráče.
   - Každému uprav statistiky jinak (click/rebirth).
   - Ověř izolaci dat mezi hráči.

5. **Restart serveru**
   - Změň data hráče, vypni server, znovu spusť.
   - Ověř konzistenci dat po restartu.
