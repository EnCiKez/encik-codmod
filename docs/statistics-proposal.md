# Propozycja systemu statystyk

> **Status: propozycja robocza, niezatwierdzona.** Dokument odpowiada na prośbę o przygotowanie propozycji. Żadne wartości poniżej nie mogą trafić do balansu produkcyjnego bez akceptacji właściciela.

## Założenia już zatwierdzone
- Każdy awans poziomu daje 5 punktów statystyk.
- Maksymalny poziom postaci wynosi 67 000.
- Projekt dopuszcza bardzo wysokie pule HP, także powyżej 15 000.
- System musi współistnieć z klasami, perkami, VIP-em i ulepszeniami gildii.
- Duże wartości HP wymagają własnego licznika HUD.

## Proponowany zestaw atrybutów

| Atrybut | Działanie | Główne ryzyko balansu |
|---|---|---|
| Żywotność | Zwiększa maksymalne HP | Zbyt duża przewaga w długich walkach |
| Siła | Zwiększa zadawane obrażenia | Kumulowanie z klasami i perkami |
| Pancerz | Ogranicza część otrzymywanych obrażeń | Nadmierna redukcja może unieważnić broń |
| Zwinność | Zwiększa szybkość poruszania | Trudność trafienia i przewaga ruchowa |
| Szczęście | Wpływa na wybrane szanse efektów i dropów | Łączenie z losowymi perkami i instakill |

## Proponowane zasady ograniczające
1. Każdy atrybut ma osobny twardy limit.
2. Bonusy z atrybutów, klas, perków, VIP-a i gildii przechodzą przez wspólny limit końcowy. Nie mogą sumować się bez ograniczeń.
3. Redukcja obrażeń ma limit końcowy, aby gracz nie stał się praktycznie nieśmiertelny.
4. Zwinność ma limit końcowy prędkości, aby nie łamać fizyki i hitboxów gry.
5. Szczęście nie zwiększa bezpośrednio szans na efekty płatne ani na nagrody ekonomiczne bez osobnej decyzji.
6. Właściciel może zmienić limity i wartości w konfiguracji, a zmiany są logowane.
7. Reset statystyk i ewentualny koszt resetu wymagają osobnej decyzji.

## Proponowany model przydzielania punktów
- Gracz otrzymuje 5 punktów za każdy awans.
- Punkty można rozdzielać pomiędzy dostępne atrybuty.
- Interfejs pokazuje aktualną wartość, koszt kolejnego punktu i pozostałe punkty.
- Serwer sprawdza limit i saldo punktów przed każdą zmianą.
- Nie pozwala wydać punktów, jeśli wynik przekroczyłby limit atrybutu lub zakres liczbowy Pawn.
- Możliwość zmiany przydziału po rozdaniu punktów pozostaje do decyzji.

## Wartości wymagające dalszego ustalenia
Nie proponuję jeszcze konkretnych przeliczników typu HP za punkt, procent obrażeń za punkt ani maksymalnej redukcji. Najpierw trzeba ustalić, czy atrybuty mają rosnąć liniowo, czy z malejącym przyrostem, oraz przeprowadzić symulację postaci na poziomach 1, 100, 1 000, 10 000 i 67 000. W przeciwnym razie konkretne liczby byłyby zgadywaniem, a nie balansem.

## Warunki zatwierdzenia
Przed implementacją właściciel zatwierdza:
- zestaw atrybutów,
- limit każdego atrybutu,
- przelicznik punktów na bonus,
- limity końcowe po kumulacji bonusów,
- zasady resetowania i ewentualny koszt resetu.

Dopiero po tych decyzjach propozycja staje się częścią wiążącej specyfikacji.
