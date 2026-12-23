# TFT Insights

Aplikacija za Teamfight Tactics koja omogućava pregled statistike šampiona i predmeta iz odigranih mečeva, istraživanje njihovih kombinacija i kreiranje timskih postava. Korisnici mogu da čuvaju i menjaju svoje postave bez interneta, pretražuju objavljene taktike i sačuvaju tuđu taktiku kao osnovu za svoju. Taktike i statistika dostupne su i na javnom vebu, dok kreatori objavljuju svoje taktike, a administratori upravljaju sadržajem i ovlašćenjima kroz zajedničku backoffice aplikaciju.

## Tim

| Ime i prezime | Broj indeksa | GitHub nalog |
| --- | --- | --- |
| Ognjen Marković | 77/24 SI | [@MarkisKV](https://github.com/MarkisKV) |
| Filip Čobeljić | 78/24 SI | [@FilipCobeljic78-24si](https://github.com/FilipCobeljic78-24si) |

## Zahtevi za temu

1. **Uloge.** Korisnik (User) u mobilnoj aplikaciji pravi i čuva svoje nacrte, pregleda statistiku i preuzima objavljene taktike. Kreator radi u obe aplikacije: u mobilnoj ima sve mogućnosti korisnika i uz to arhivira svoje taktike, a u backoffice-u radi sa tabelom svojih taktika, uređuje ih, objavljuje i arhivira. Administrator radi u backoffice-u: dodeljuje i oduzima kreatorska ovlašćenja, moderira sve javne taktike i raspoređuje ih po tier listi. Pregled javnog sadržaja ne zahteva nalog.
2. **Stanja.** Taktika ima četiri stanja: nacrt, objavljena, sakrivena i arhivirana. Kreator objavljuje svoj nacrt i može da arhivira svoju taktiku. Administrator može da sakrije objavljenu taktiku uz obrazloženje i da je ponovo učini javnom nakon ispravki. Sakrivenu taktiku kreator može da uređuje, ali ne može samostalno da je ponovo objavi. Arhivirana taktika više nije javno dostupna.
3. **Pravila.** Kreator uređuje i objavljuje samo svoje taktike. Postava ne može imati dva šampiona na istom polju niti više od tri predmeta po šampionu. Objavljivanje zahteva važeće kreatorsko ovlašćenje koje dodeljuje administrator. Ako administrator sakrije taktiku, njen autor ne može ponovnim objavljivanjem da zaobiđe tu odluku; vraćanje u javni prikaz zahteva administratorsku odluku. Tier S na tier listi patcha prima najviše tri kompozicije. Ovo pravilo zavisi od rasporeda koji prave i drugi administratori, pa o njemu konačno odlučuje server: kada dva administratora istovremeno pokušaju da zauzmu poslednje mesto, prolazi samo jedan, a drugi dobija poruku da je tier pun. Server konačno proverava i ovlašćenja, pravila i dozvoljene promene stanja.
4. **Rad bez mreže.** Mobilna aplikacija i bez interneta prikazuje tier listu, detalj kompozicije i taktike prijavljenog korisnika, iz baze na telefonu. Korisnik bez mreže menja svoj postojeći nacrt (naslov, šampione na tabli i njihove predmete), a kreator arhivira svoju taktiku. Promene čekaju u redu na telefonu, ostaju posle ponovnog pokretanja i stižu na server tačno jednom kada se veza vrati. Novi nacrt, kopija tuđe taktike i brisanje nacrta traže vezu, jer id novog nacrta daje server, a brisanje je konačno.
5. **Posao za osoblje.** Kreatori u backoffice aplikaciji rade sa tabelom svojih taktika, pretragom i filtriranjem po stanju, uređuju raspored šampiona, predmete i opis i objavljuju i arhiviraju svoje taktike. Administratori imaju pregled svih taktika, mogućnost skrivanja sadržaja uz obrazloženje, raspoređivanje objavljenih taktika po tier listi i upravljanje kreatorskim ovlašćenjima. Pregled većeg broja taktika i uređivanje postave i opisa prilagođeni su većem ekranu.
6. **Javni sadržaj.** Objavljene taktike sa opisima, postavama i preporučenim predmetima dostupne su bez prijave, na zasebnim stranicama koje pretraživači mogu da indeksiraju. Javni pregled statistike omogućava filtriranje po šampionu, predmetu i broju zvezdica, uz prikaz broja posmatranja, prosečnog plasmana i učestalosti završavanja među prva četiri ili na prvom mestu.

## Delovi sistema

| Deo | Korisnici | Tehnologija | Platforme |
| --- | --- | --- | --- |
| Mobilna aplikacija | posetioci, korisnici, kreatori | Flutter | Android (i Windows, za proveru bez plugina) |
| Backoffice | kreatori, administratori | Flutter | Windows, veb |
| Javni veb | svi posetioci | Jaspr | pregledač |
| Server | ostali delovi sistema | Relic, PostgreSQL | Linux |
| Domenski paket | svi delovi sistema | Dart | sve |

Svi delovi koriste isti domenski paket, u kome su modeli, stanja taktike i poslovna pravila. Server čuva zajedničke podatke i ponovo proverava pravila i ovlašćenja. Nacrti se čuvaju na serveru, a mobilna aplikacija čuva poslednje podatke u svojoj bazi i radi i bez mreže.

U KT4 server preuzima podatke o završenim mečevima preko Riot API-ja i iz njih izračunava statistiku šampiona i predmeta. Početna verzija će koristiti ograničen uzorak rangiranih mečeva za jedan set i verziju igre, a uz statistiku će se prikazivati veličina uzorka i period prikupljanja podataka.

```mermaid
flowchart LR
  M[Mobilna aplikacija] --> S[Server]
  B[Backoffice] --> S
  W[Javni veb] --> S
  S --> DB[(PostgreSQL)]
  S --> R[Riot API]
```

## Stanje projekta

Završene su prve tri kontrolne tačke: mobilna aplikacija i backoffice rade nad serverom, sa prijavom i ulogama, server ponovo proverava ista pravila iz domenskog paketa, a mobilna aplikacija radi i bez mreže (odeljak [Rad bez mreže](#rad-bez-mreže)). Taktike pripadaju setu igre, a tier lista patchu (odeljak [Setovi i patchevi](#setovi-i-patchevi)). Javni veb i statistika iz Riot API-ja dolaze u četvrtoj tački.

- **Server** (Relic i PostgreSQL, podiže se sa Docker Compose): čuva taktike, setove i patcheve (trenutno Set 19, patch 19.2b), katalog šampiona i predmeta svakog seta i naloge. Svaki poziv koji menja podatke ide kroz iste slučajeve korišćenja kao u aplikacijama, a pozivaoca zna samo iz prijave koju je sam izdao.
- **Mobilna aplikacija** (Android):
  - **Kompozicije:** javna tier lista patcha 19.2b (S, A, B, C, Situaciona) sa objavljenim taktikama svih kreatora; dostupna i bez prijave, kao i detalj objavljene taktike. Dugme Patch otvara PATCHEVE: izmene u igri i pomeranja na tier listi za svaki patch trenutnog seta.
  - **Moje kompozicije:** posle prijave Objavljene i Nacrti, a arhivirane iza prekidača u zaglavlju; kada počne novi set, padajući meni bira i stari, a Novi nacrt postoji samo u trenutnom setu. Bez prijave ekran poziva na prijavu.
  - Detalj taktike sa varijantama, ranom i kasnom tablom, fleksibilnim jedinicama, prioritetom predmeta i savetima po fazama; arhiviranje svoje taktike uz potvrdu, a tuđa objavljena taktika može da se sačuva kao nacrt.
  - Uređivač nacrta sa tablom na kojoj se šampioni postavljaju i prevlače; proverava pravila i javlja greške na srpskom.
  - Prijava ostaje posle restarta (Keystore), ističe posle vremena iz podešavanja servera i briše se odjavom. Administrator ne može da se prijavi u mobilnu aplikaciju.
  - Bez mreže: sve iznad se čita iz baze na telefonu, a Arhiviraj i izmena postojećeg nacrta čekaju u redu dok se veza ne vrati. Dugme u zaglavlju detalja drži ekran uključen dok je kompozicija otvorena.
- **Backoffice** (Windows i veb), posle prijave kreatora ili administratora:
  - **Administrator:** tabela svih taktika sa filterom po stanju i po tieru, pretragom i bočnim panelom; skrivanje uz obrazloženje, vraćanje u javni prikaz, uređivanje i raspoređivanje po tier listi; Novi patch počinje sledeći patch ili novi set.
  - **Kreator:** tabela samo njegovih taktika u svim stanjima; uređivanje, objavljivanje i arhiviranje.
  - Osveži i F5 ponovo učitavaju podatke, pa se promena iz mobilne aplikacije vidi posle osvežavanja. Korisnik mobilne aplikacije ne može da se prijavi u backoffice.
- **Pravilo o kome odlučuje server:** tier S prima najviše tri kompozicije. Server ga proverava u transakciji koja zaključa red patcha, pa od dva istovremena pokušaja prolazi samo jedan. Drugi dobija poruku „Tier S je pun (najviše 3 kompozicije).“ i ponovo učitan raspored.

### Zavisno od teme

| Pitanje | Naš izbor | Odbačeno |
| --- | --- | --- |
| Vrsta pravila | Ograničen broj: tier S prima najviše 3 kompozicije | Jedan prelaz iz stanja (sakrivanje protiv arhiviranja), koji ostaje kao dodatna zaštita |
| Ko čuva pravilo | Server: transakcija zaključa red patcha (`FOR UPDATE`) i poziva isti `placeTactic` iz domena | Okidač ili ograničenje u bazi (pravilo dvaput, van domena); brava u memoriji servera; provera bez brave |
| Šta vidi zakasneli | 409 `tier-full` sa granicom, poruka „Tier S je pun (najviše 3 kompozicije).“ i ponovo učitan raspored | Tiho prepisivanje; izbacivanje najstarije kompozicije iz S |
| Šta vidi koja uloga | Bez prijave i korisnik: objavljene; kreator: i svoje; administrator: sve | Sve svima, uz filtriranje na klijentu |
| Vreme i stanja na mreži | ISO-8601 u UTC; stanje kao objekat sa `kind` i podacima | Unix sekunde; stanje kao goli string |
| Deo velike liste | Cela lista (oko 50 taktika) | `offset` / `limit`, koji dolazi sa javnim vebom |
| Tuđa promena | Osvežavanje (povlačenje, Osveži i F5, posle svake akcije) | WebSocket ili SSE |
| Fotografije i fajlovi | Nema ih; ikonice su lokalne | — |
| Pregledač | CORS i httpOnly cookie na serveru | Token u `localStorage` |
| Sesija | Potpisan JWT; odjava briše token i cookie, a token ističe posle `SESSION_TTL_MINUTES` | Tabela sesija sa opozivom |
| Bez prijave | Kompozicije i detalj objavljene taktike | Prijava za sve |
| Ko menja tuđi zapis | Administrator (sakriva, vraća, raspoređuje i uređuje dok taktika nije arhivirana); kreator samo svoje | Kreatori menjaju i tuđe taktike |

## Setovi i patchevi

TFT menja set otprilike na četiri meseca, a patch na dve nedelje. Taktika, šampion i predmet pripadaju setu, a set patcha je deo id-a pre tačke (`19.2b` je Set 19). Početni podaci su Set 19: tier lista patcha 19.2b sa TFT Academy-ja (40 kompozicija sa varijantama, fleks jedinicama i savetima po fazama), još sedam Markovih taktika van liste i patchevi 19.1, 19.1b, 19.1c, 19.2 i 19.2b sa izmenama na srpskom.

| Pitanje | Naš izbor | Odbačeno |
| --- | --- | --- |
| Šta je javno | Samo trenutni set: Kompozicije, tabela u backoffice-u i tier lista | Svi setovi, uz filter |
| Stari set | Vidi ga samo autor, u Mojim kompozicijama preko padajućeg menija; nema tier listu ni patcheve | Brisanje starih taktika |
| Istorija | Samo aktivna tier lista; svaki patch trenutnog seta čuva izmene u igri i pomeranja na tier listi, od početka patcha do sada | Snimak cele tier liste za svaki patch |
| Novi patch | Administrator u backoffice-u: isti set zadržava listu, novi set počinje praznu i briše patcheve starog seta | Automatski sa Riot-a, koji dolazi u četvrtoj tački |
| Katalog | Po setu (`/api/v1/catalog?set=19`); isti id predmeta postoji u više setova, pa je ključ (set, id) | Jedan katalog za sve setove |

**Pomeranja.** Server ih upisuje u istoj transakciji kao i raspored. Ako se kompozicija pomeri dvaput u istom patchu, ostaje jedno pomeranje, od tiera sa početka patcha do sadašnjeg (A → S → B je A → B), a povratak na početni tier briše pomeranje.

### Kako proveriti setove

1. Kompozicije: dugme Patch 19.2b otvara PATCHEVE. Na vrhu je 19.2b sa „JAXDD S → A“ i izmenama, pa 19.2 do 19.1.
2. Backoffice kao `ana`: pomerite kompoziciju na tier listi. Na telefonu, posle povlačenja liste, PATCHEVI pokazuju pomeranje.
3. Novi patch u backoffice-u: `19.2` dijalog odbija. `19.3` sa izmenama (`+ Jinx: više štete.`) počinje patch, a lista ostaje. `20.1` počinje Set 20: Kompozicije su prazne, a PATCHEVI imaju samo 20.1.
4. Posle Seta 20, Moje kompozicije kao `marko` imaju padajući meni: Set 19 prikazuje Markove taktike i njihovu arhivu, bez Novog nacrta. Početne podatke posle toga vraća `docker compose down -v`.

## Rad bez mreže

Bez mreže radi mobilna aplikacija. Igrač otvara kompozicije bilo gde, na mobilnim podacima koji dolaze i odlaze, a svoje nacrte nosi sa sobom. Bez veze može da bude od nekoliko minuta (metro, lift) do više dana (put). Tada treba da vidi tier listu, detalj kompozicije i svoje taktike, da arhivira svoju taktiku i menja svoj nacrt, i da zna koliko su podaci stari i šta još nije poslato. Iste taktike menjaju najmanje dva uređaja: autor na telefonu i administrator (ili sam autor) u backoffice-u. Backoffice ostaje na mreži: kreatori i administratori rade za stolom sa stalnom vezom, a o tier listi ionako odlučuje server. Kada server nije dostupan, backoffice to kaže i zadržava poslednje podatke.

| Pitanje | Naš izbor | Odbačeno |
| --- | --- | --- |
| Ekrani bez mreže | Kompozicije, Moje kompozicije sa arhivom, detalj i uređivač postojećeg nacrta, svi samo iz baze na telefonu (drift) | Prijava, Novi nacrt i Sačuvaj kao nacrt (id daje server), Obriši nacrt (konačno), ceo backoffice |
| Šta se čuva | Ono što je server poslednje vratio prijavljenom korisniku (oko 50 taktika sa svim varijantama), tier lista sa patchevima trenutnog seta, katalog po setu i korisnik, kao JSON iz ugovora | Keš pojedinačnih ekrana; sami HTTP odgovori |
| Odjava i istek prijave | Brišu korisnika, taktike i tier listu; javni katalog i red promena ostaju. Bez veze aplikacija pre odjave upozori da prijava traži server | Brisanje promena koje čekaju; zadržavanje podataka |
| Promene bez mreže | Arhiviraj i izmena postojećeg nacrta, odmah vidljive uz oznaku „Čeka slanje“ | Objavljivanje, skrivanje i tier lista (odluke administratora i servera), novi nacrt, brisanje |
| Čije vreme važi | Serverovo, kada promena stigne; do tada telefon prikazuje svoje | Vreme telefona, kome treba ograničenje za pogrešan sat |
| Kada red šalje | Pri pokretanju, odmah posle promene, pri svakom osvežavanju (povlačenje i na svakih 30 s), jednu po jednu, redom | Osluškivanje mreže (još jedan plugin); slanje u pozadini dok je aplikacija zatvorena |
| Konflikt | Prva promena pobeđuje | Poslednja pobeđuje (tiho poništava odluku administratora); korisnik bira |

**Ponavljanje.** Svaka promena dobija ključ (`Idempotency-Key`, UUID) kada nastane i šalje ga pri svakom pokušaju. Server pamti ključ 7 dana: isti ključ i isto telo dobijaju sačuvan odgovor bez nove promene (uz `Idempotent-Replayed: true`), a isti ključ sa drugim telom 422 `idempotency-key-reused`. Red šalje samo promene prijavljenog autora.

| Odgovor servera | Šta red radi |
| --- | --- |
| 2xx | Promena izlazi iz reda, a telefon čuva odgovor servera |
| Bez odgovora za 10 s, bez veze, 5xx, 408, 429, 409 `idempotency-key-in-use` | Promena ostaje i šalje se ponovo, sa istim ključem, pri sledećem okidaču |
| 401 (prijava je istekla) | Promena čeka da se isti korisnik ponovo prijavi |
| Domenska greška (409 `invalid-transition`, 409 `edited-meanwhile` i ostale), 422 `idempotency-key-reused`, nepoznat kod, drugi 4xx | Promena izlazi iz reda kao odbijena, a telefon ponovo učitava taktiku sa servera |

Red ne odustaje posle određenog broja pokušaja, jer telefon može da bude bez mreže danima. Promena koja se šalje ponovo čeka sledeći okidač, najkasnije 30 s dok je aplikacija otvorena, a red staje tek kada je server prihvati ili odbije.

Promena se ne gubi tiho: odjava je ne briše (sa promenama koje čekaju aplikacija pre odjave pita i kaže da se šalju kada se isti korisnik ponovo prijavi), istek prijave je samo zadrži, a drugi korisnik na istom telefonu je ne vidi i ne šalje.

**Konflikti.** Prva promena pobeđuje. Promena stanja važi samo iz stanja u kome je napravljena (telo nosi `from`), a izmena samo nad verzijom na kojoj je napravljena (`basedOn`, vreme poslednje izmene). Ako je taktika već u stanju koje promena traži, na primer arhivirana dvaput, to je ista namera: server odgovara uspehom i stanjem zapisanim prvi put. Primer: Marko bez mreže arhivira objavljenu taktiku, a Ana je u backoffice-u u međuvremenu sakrije. Kada se veza vrati, server odbija arhiviranje sa 409 `invalid-transition` i taktika je sakrivena na oba uređaja.

**Odbijena promena.** Na obe kartice mobilne aplikacije pojavljuje se traka, na primer „Server nije prihvatio arhiviranje „Ashe Lulu“. Taktiku je u međuvremenu sakrio administrator. Prikazano je stanje sa servera.“, sa dugmetom U redu. Traka ostaje i posle ponovnog pokretanja, dok je autor ne zatvori. „Nema veze sa serverom.“ je posebna poruka: traka na dnu tada kaže od kada su prikazani podaci i nudi Pokušaj ponovo.

**Plugin.** `plugins/screen_awake` je naš plugin: Kotlin preko Pigeon-a postavlja `FLAG_KEEP_SCREEN_ON` dok je otvoren detalj kompozicije i dugme u zaglavlju uključeno, jer telefon leži pored tastature dok igra traje na računaru. Aplikacija ga koristi preko porta `ScreenAwake`, a plugin je adapter. Dozvola nije potrebna. Na Windows-u plugin nema implementaciju: aplikacija radi, a dugme na dodir kaže „Ovaj uređaj ne može da drži ekran uključen.“

### Kako proveriti

Server i telefon kao u [Pokretanju](#pokretanje), prijava kao `marko`. Telefon povezan bežično gubi `adb` u režimu rada u avionu, pa se veza prekida sa `adb reverse --remove tcp:8080` (ili `docker compose stop server`), a vraća sa `adb reverse tcp:8080 tcp:8080` (ili `docker compose start server`). Posle `adb reverse --remove` aplikacija i dalje koristi vezu koja je već otvorena, dok ona ne miruje 15 s, pa pre sledećeg koraka sačekajte da traka kaže „Nema veze sa serverom.“ (najkasnije 30 s).

1. Prekinite vezu i povucite listu: traka kaže „Nema veze sa serverom. Prikazani su podaci od …“, a lista ostaje.
2. Na objavljenoj taktici izaberite Arhiviraj: taktika je odmah u arhivi, sa oznakom „Čeka slanje“. Ugasite aplikaciju i otvorite je ponovo: Marko, podaci i oznaka su tu.
3. Izmenite jedan nacrt dvaput i ponovo pokrenite aplikaciju; oznaka je i na nacrtu.
4. Vratite vezu i povucite listu: oznake nestaju, a backoffice posle Osveži pokazuje arhiviranu taktiku i drugu izmenu nacrta.
5. Konflikt: bez veze arhivirajte drugu objavljenu taktiku, a u backoffice-u je kao `ana` sakrijte. Kada se veza vrati, na telefonu se pojavljuje traka sa razlogom i taktika je sakrivena na oba mesta.
6. Bez veze napravite promenu, pa izaberite Odjavi se: aplikacija pita. Kada se veza vrati, prijava kao `korisnik1` je ne vidi i ne šalje, a ponovna prijava kao `marko` je šalje.
7. Isti ključ dvaput preko servera (u Git Bash-u ili WSL-u):

   ```sh
   TOKEN=$(curl -s localhost:8080/api/v1/sessions -H 'Content-Type: application/json' -d '{"username":"marko","password":"tft-demo"}' | sed 's/.*"token":"\([^"]*\)".*/\1/')
   KEY=$(date +%s)
   for i in 1 2; do curl -si localhost:8080/api/v1/tactics/t-37/archive -H "Authorization: Bearer $TOKEN" -H "Idempotency-Key: demo-$KEY" -H 'Content-Type: application/json' -d '{"from":"published"}'; done
   ```

   Oba odgovora imaju isto telo, a drugi i `Idempotent-Replayed: true`. Isti ključ sa telom `{"from":"draft"}` dobija 422 `idempotency-key-reused`.

Telefon bez dodatka: `flutter run -d windows` u `apps/mobile` pokreće istu aplikaciju u prozoru, sa svojom bazom.

## Pokretanje

Potrebni su Docker (Docker Desktop na Windows-u i macOS-u) i Flutter 3.47.

### Baza i server

Iz korena repozitorijuma:

```sh
cp .env.example .env    # Windows: copy .env.example .env
docker compose up -d --build
```

`compose.yaml` podiže tri servisa:

| Servis | Šta radi | Adresa |
| --- | --- | --- |
| `db` | PostgreSQL 17 | `127.0.0.1:5436` |
| `migrate` | dbmate primeni migracije iz `apps/server/migrations`, pa izlazi | — |
| `server` | server u Dartu na Relic-u, slika iz `apps/server/Dockerfile` | http://localhost:8080 |

Lozinka baze, `DEMO_PASSWORD`, `JWT_SECRET` i portovi su u `.env`, koji nije u git-u. Ako je port zauzet, promenite ga u `.env`: `POSTGRES_PORT` (i isti port u `DATABASE_URL`), `SERVER_PORT` (aplikacije tada pokrenite sa `--dart-define=SERVER_URL=http://localhost:<port>`) ili `ADMINER_PORT`. Kada je baza prazna, server upisuje početne podatke: 47 taktika Seta 19, tier listu patcha 19.2b, patcheve 19.1–19.2b, katalog i naloge. Baza napravljena pre Seta 19 ima stare podatke, pa je treba isprazniti sa `docker compose down -v`.

Provera: `docker compose ps -a` (servis `migrate` je `Exited (0)`) i `curl localhost:8080/health` (odgovor `ok`; u PowerShell-u `curl.exe`).

| Komanda | Šta radi |
| --- | --- |
| `docker compose logs server` | ispis servera; `logs migrate` za migracije |
| `docker compose up -d --build server` | nova slika servera posle izmene u `apps/server` ili u paketima |
| `docker compose down` | gasi sistem, podaci ostaju |
| `docker compose down -v` | gasi sistem i briše bazu; sledeći `up -d` kreće od nule |

Baza u pregledaču: `docker compose --profile tools up -d adminer`, pa http://127.0.0.1:8082 (prijava ide sama, podacima iz `.env`). SQL iz terminala: `docker compose exec db psql -U tft -d tft_insights`.

Server bez kontejnera, za debugger i brži restart:

```sh
docker compose stop server
cd apps/server
dart run bin/server.dart    # Ctrl+C zaustavlja
```

Testovi servera traže pokrenutu bazu i rade nad posebnom bazom `tft_insights_test`: u `apps/server` pokrenuti `dart test`.

### Aplikacije

Aplikacije rade nad serverom. Android emulator ga nalazi na `10.0.2.2:8080`, a telefon preko USB-a uz `adb reverse tcp:8080 tcp:8080` i `flutter run --dart-define=SERVER_URL=http://localhost:8080` (na mreži: `SERVER_URL=http://<IP računara>:8080`). Pregledač sme da zove server samo sa adrese iz `CORS_ORIGINS` u `.env`; `.env.example` dozvoljava backoffice (`http://localhost:8081`).

U korenu repozitorijuma `flutter pub get`, pa svaka aplikacija u svom terminalu:

```sh
cd apps/mobile
flutter run    # ili -d windows
```

```sh
cd apps/backoffice
flutter run -d windows    # ili -d chrome --web-port 8081
```

Testovi se pokreću sa `dart test` u paketima i `flutter test` u aplikacijama. Ikonice šampiona i predmeta nisu deo repozitorijuma, pa aplikacije bez njih prikazuju imena.

### Demo nalozi

Lozinka za sve naloge je vrednost `DEMO_PASSWORD` iz `.env` (`tft-demo`).

| Nalog | Ime | Uloga | Aplikacija |
| --- | --- | --- | --- |
| `korisnik1`, `korisnik2` | Petar, Mina | korisnik | mobilna |
| `marko`, `tftinsights`, `luka`, `jovana` | Marko, TFT Insights, Luka, Jovana | kreator | mobilna i backoffice |
| `ana`, `admin2` | Ana, Ivana | administrator | backoffice |
