# Ben's Tale

Ben's Tale je jednoduchá tower defense hra vytvořená v Godot 4.6 jako školní závěrečný projekt.

Hlavním hrdinou je Ben, dvouletý veselý kluk. Brání svůj hrací koutek před legračními nepořádníky pomocí hračkových obran, barevných kostek a své schopnosti Veselý výskok.

## Spuštění
1. Otevřete Godot 4.6.
2. Zvolte Import.
3. Vyberte soubor `project.godot`.
4. Spusťte hlavní scénu.

## Obsah hry
- 3 levely.
- Každý level má 5 vln.
- Pátá vlna každého levelu je boss vlna s dalším doprovodem nepřátel.
- Každý level má jiného bosse.
- 4 typy hračkových obran.
- Mobilní hrdina Ben s automatickým útokem.
- Aktivní schopnost Veselý výskok.
- Herní měna kostky a životy jako srdíčka.
- Hlavní menu a generovaná hudba.

## Ovládání
- Myší vyberete typ obrany.
- Kliknutím na barevný kruh postavíte obranu.
- Kliknutím na existující obranu ji vyberete a pokusíte se ji vylepšit.
- Tlačítkem Přesun Bena vyberete nové místo pro hrdinu.
- Tlačítkem Benova schopnost spustíte Veselý výskok.
- Tlačítkem Spustit vlnu spustíte další vlnu nepřátel.

## Vyvážení
Hra je navržená tak, aby nebyla ani příliš snadná, ani příliš těžká. Hráč musí kombinovat levné rychlé obrany, zpomalení, silnější útoky, plošné efekty a Benovu schopnost. Bossové jsou nebezpeční, ale porazitelní při dobrém rozmístění obran a správném použití hrdiny.

## Styl
Původní temná stylizace byla nahrazena vlastním dětským stylem. Grafika je programově kreslená přímo ve skriptech a nepoužívá externí chráněné assety.

## Volitelná Benova fotka v menu
Hlavní menu je připravené tak, že pokud do složky `assets/` vložíte obrázek s názvem `ben_photo.png`, hra ho automaticky zobrazí v rámečku v úvodním menu. Pokud soubor chybí, zobrazí se bezpečný kreslený smajlík.

Doporučení: pro školní odevzdání je praktičtější použít buď kreslený avatar, nebo fotku, se kterou souhlasí rodina. U veřejného repozitáře je lepší fotku dítěte nedávat.

## Velikost okna a škálování

Projekt je nastavený na základní rozlišení 1280 × 720, ale používá škálování `canvas_items` a režim `expand`.
To znamená, že když uživatel zvětší okno, zvětší se i samotná hra a nezůstane malá uprostřed obrazovky.
Výchozí spuštění okna je nastavené na větší rozměr 1600 × 900.

## Celá obrazovka na MacBooku

Projekt je nastavený tak, aby se 2D hra škálovala s velikostí okna.
Na MacBooku můžeš použít zelené systémové tlačítko celé obrazovky, nebo přímo ve hře stisknout klávesu **F**.
Klávesa **F** přepíná mezi oknem a fullscreen režimem. Hra používá Godot stretch režim `canvas_items` a `expand`, takže se herní plocha při fullscreen režimu zvětší přes celou obrazovku.

## Úprava herního UI

Horní herní lišta je zmenšená na výšku, aby méně překrývala mapu.
Popis aktuálního levelu je přesunutý níže do samostatného panelu pod horní lištou.
Tlačítka věží, přesunu Bena, schopnosti a restartu jsou záměrně kompaktnější.
