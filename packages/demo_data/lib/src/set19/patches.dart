import 'package:domain/domain.dart';

final seedPatches = [
  Patch(
    id: const PatchId('19.2b'),
    releasedOn: DateTime.utc(2026, 12, 18),
    notes: const [
      PatchNote(change: NoteChange.nerf, text: 'Annie: štit 325/375/525 AP → 300/350/475 AP.'),
      PatchNote(change: NoteChange.nerf, text: 'Jax: šteta pojačanog napada 200/300/480 AP → 190/285/450 AP.'),
    ],
    moves: const [TierMove(tactic: TacticId('t-46'), title: 'JAXDD', from: Tier.s, to: Tier.a)],
  ),
  Patch(
    id: const PatchId('19.2'),
    releasedOn: DateTime.utc(2026, 12, 15),
    notes: const [
      PatchNote(change: NoteChange.adjust, text: 'Gold Subscription: zlato stiže svake faze, a ne svake druge.'),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Superstar: nova kopija stiže na svake 3 borbe umesto 2, a broje se sve borbe.',
      ),
      PatchNote(
        change: NoteChange.buff,
        text: 'Arcanist: AP celog tima sa 6 jedinica 30% → 35%, a Arcanist jedinica 75% → 80%.',
      ),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Classical: lečenje sa 4 jedinice 10% → 8%; pojačanje štete sa 6 jedinica 35% → 38%.',
      ),
      PatchNote(change: NoteChange.buff, text: 'Heartsteel: pojačani efekat sa 7 jedinica +120% → +140%.'),
      PatchNote(change: NoteChange.buff, text: 'Hitmaker: AD velikog pucnja sa 4 jedinice 40% → 45%.'),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Illbeats: šansa za zlato 0–18% → 0–24%, ali manje zlata po ubistvu na fazama 4 i 6.',
      ),
      PatchNote(change: NoteChange.buff, text: 'Jazz: prerađen prag od 4 jedinice, Jazz šampioni dobijaju 50% više.'),
      PatchNote(
        change: NoteChange.buff,
        text: 'True Damage: kazna za poraz na B strani 20% → 10%; Bling po porazu 20 → 22.',
      ),
      PatchNote(change: NoteChange.buff, text: 'Lillia: lečenje 305/375/575/775 AP → 330/400/600/800 AP.'),
      PatchNote(change: NoteChange.buff, text: 'Neeko: šteta sposobnosti 70/105/155/275 AP → 74/110/165/285 AP.'),
      PatchNote(change: NoteChange.buff, text: 'Varus: početna mana 30/70 → 30/65.'),
      PatchNote(change: NoteChange.nerf, text: 'Ziggs: šteta pri udarcu 37/56/84 AP → 33/50/75 AP.'),
      PatchNote(change: NoteChange.nerf, text: 'Ashe: efikasnost efekata pri udarcu 60% → 45%.'),
      PatchNote(change: NoteChange.buff, text: 'Camille: šteta sposobnosti 180/270/450/800 AD → 195/290/475/825 AD.'),
      PatchNote(change: NoteChange.nerf, text: 'Gragas: lečenje 60/66/74/85 AP → 55/60/65/75 AP.'),
      PatchNote(change: NoteChange.nerf, text: 'Jax: šteta EDM lasera 50/75/115 AP → 42/63/100 AP.'),
      PatchNote(
        change: NoteChange.buff,
        text: 'Renata Glasc: šteta sposobnosti 160/240/580/985 AP → 175/260/600/1000 AP.',
      ),
      PatchNote(change: NoteChange.nerf, text: 'Seraphine: šteta sposobnosti 550/825/1160 AP → 520/780/1150 AP.'),
      PatchNote(change: NoteChange.buff, text: 'Tristana: šteta sposobnosti 135/205/310/530 AD → 140/210/315/535 AD.'),
      PatchNote(change: NoteChange.buff, text: 'Ekko: pasivno vraćanje 30% → 35%.'),
      PatchNote(change: NoteChange.nerf, text: 'Evelynn: ignorisanje otpornosti 40% → 35%.'),
      PatchNote(change: NoteChange.buff, text: "K'Sante: štit 550/650/800/950 AP → 600/700/850/1000 AP."),
      PatchNote(change: NoteChange.nerf, text: 'Aurora: najveći skok sposobnosti 10 → 4 polja.'),
      PatchNote(change: NoteChange.nerf, text: 'Graves: efikasnost efekata pri udarcu 60% → 40%.'),
      PatchNote(change: NoteChange.buff, text: 'Jinx: šteta po raketi 43/65 AD → 45/68 AD.'),
      PatchNote(change: NoteChange.adjust, text: 'Kayle: trajanje sposobnosti 4 s → 4,5 s.'),
      PatchNote(change: NoteChange.buff, text: 'Thresh: početno lečenje 320/440 AP → 340/475 AP.'),
      PatchNote(change: NoteChange.buff, text: 'Aphelios: osnovni AD 60 → 65.'),
      PatchNote(change: NoteChange.buff, text: 'Dr. Mundo: otpornosti 60 → 65; lečenje na početku 30% → 40%.'),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Twisted Fate: šteta glavnoj meti 110/165 → 125/190 AP; manja isplata za pet istih karata.',
      ),
      PatchNote(
        change: NoteChange.nerf,
        text: 'Tenkovi od 4 zlatnika sa tri zvezdice (Garen, Leona, Shyvana, Thresh, Yorick, Zac) leče i štite manje.',
      ),
      PatchNote(
        change: NoteChange.buff,
        text: 'Jedinice od 5 zlatnika sa tri zvezdice (Aphelios, Nidalee, Pyke, Vi, Vladimir) nanose mnogo više štete.',
      ),
      PatchNote(
        change: NoteChange.buff,
        text: "Pojačani predmeti: Adaptive Helm, Dragon's Claw, Nashor's Tooth i Steadfast Heart.",
      ),
      PatchNote(change: NoteChange.nerf, text: 'Double Up: manje plena u celoj partiji.'),
    ],
  ),
  Patch(
    id: const PatchId('19.1c'),
    releasedOn: DateTime.utc(2026, 12, 8),
    notes: const [
      PatchNote(
        change: NoteChange.adjust,
        text: 'Illbeats: broj decibela 10/15/18 → 10/16/18; pojačani bonusi sa 4 jedinice 65% → 50%.',
      ),
      PatchNote(change: NoteChange.buff, text: 'Ionic Spark: AD i AP sa 5 jedinica 22% → 25%.'),
      PatchNote(change: NoteChange.nerf, text: 'K/DA: smanjenje mane na tri zvezdice 10% → 8%.'),
      PatchNote(change: NoteChange.buff, text: 'Pentakill: AD i AP 15/30/35% → 15/35/40%.'),
      PatchNote(change: NoteChange.buff, text: 'Illaoi: slava po bacanju 2 → 3; potrebna slava 185 → 175.'),
      PatchNote(change: NoteChange.buff, text: "Kai'Sa: šteta sposobnosti 33/50/80 AD → 35/53/85 AD."),
      PatchNote(
        change: NoteChange.nerf,
        text: 'Garen: Synthwave štit 50% → 40% štitova i lečenja; trajanje 6 s → 4 s.',
      ),
      PatchNote(change: NoteChange.nerf, text: 'Vayne: smanjenje štete 50% → 40%.'),
      PatchNote(change: NoteChange.buff, text: 'Wukong: lečenje 375/450 AP → 400/500 AP.'),
      PatchNote(
        change: NoteChange.buff,
        text: 'Yone: šteta završnog udarca 200/300 → 235/350; Heartsteel probijanje oklopa 25% → 30%.',
      ),
      PatchNote(change: NoteChange.buff, text: 'Akali (True Damage): šteta jednoj meti 520/780 AP → 550/835 AP.'),
      PatchNote(change: NoteChange.buff, text: 'Aphelios: mana 40/180 → 50/180; šteta čakrama 8/12 AD → 9/14 AD.'),
      PatchNote(change: NoteChange.buff, text: 'Gwen: šteta podeljene sposobnosti 830/1300 AP → 870/1375 AP.'),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Lee Sin: zdravlje 1200 → 1300; osnovna šteta 175/280 AD → 200/320 AD; treći udarac 250% → 225%.',
      ),
      PatchNote(
        change: NoteChange.buff,
        text: 'Mordekaiser: zdravlje 1200 → 1250; šteta udarca 300/480 AP → 315/500 AP.',
      ),
      PatchNote(
        change: NoteChange.nerf,
        text: 'Smeech: šteta po površini 315/475 AD → 225/350 AD; šteta jednoj meti 215/325 AD → 200/300 AD.',
      ),
      PatchNote(
        change: NoteChange.nerf,
        text: 'Twisted Fate: četiri iste karte daju jednu jedinicu od 4 i jednu od 3 zlatnika i 6 zlatnika.',
      ),
      PatchNote(change: NoteChange.nerf, text: 'Zeri: probijanje oklopa sposobnošću 40% → 35%.'),
      PatchNote(change: NoteChange.nerf, text: 'Lifeguard on Duty: AD po sekundi 12% → 9%.'),
      PatchNote(change: NoteChange.buff, text: 'Heartsteel Prismatic Tour: potrebno manje ublažene i fizičke štete.'),
      PatchNote(change: NoteChange.nerf, text: 'The Collector: šansa za zlato 33% → 25%.'),
      PatchNote(change: NoteChange.nerf, text: 'Prodigy Emblem: mana po 1% zdravlja 10 → 15.'),
    ],
  ),
  Patch(
    id: const PatchId('19.1b'),
    releasedOn: DateTime.utc(2026, 12, 2),
    notes: const [
      PatchNote(
        change: NoteChange.nerf,
        text: 'Collab: manje nagrade na fazama 3, 4 i 5 i ređe nagrade od 3 zlatnika na fazama 3 i 4.',
      ),
      PatchNote(change: NoteChange.nerf, text: 'Seraphine: šteta sposobnosti sa tri zvezdice 1240 AP → 1160 AP.'),
      PatchNote(change: NoteChange.nerf, text: 'Ahri: šteta Foxfire 28/42 AP → 27/40 AP.'),
      PatchNote(change: NoteChange.buff, text: 'Kayle: dodatna šteta po maču 42/63 AP → 45/68 AP.'),
      PatchNote(
        change: NoteChange.buff,
        text: 'Yone: udarci na glavnu metu 50% → 60%; šteta malih udaraca 40/60 → 42/63.',
      ),
      PatchNote(change: NoteChange.nerf, text: 'Sona: K/DA obnova mane 30 → 22; ukupna mana 220 → 240.'),
    ],
  ),
  Patch(
    id: const PatchId('19.1'),
    releasedOn: DateTime.utc(2026, 12, 1),
    notes: const [
      PatchNote(
        change: NoteChange.adjust,
        text: 'Početak Seta 19, Prismatic Tour: 94 šampiona i jedinice koje se otključavaju.',
      ),
      PatchNote(change: NoteChange.adjust, text: 'Nivo 8 košta 60 iskustva umesto 56.'),
      PatchNote(
        change: NoteChange.nerf,
        text:
            'Prismatic zadaci za Heartsteel, K/DA, Pentakill, True Damage i Ionic Spark važe samo na Prismatic pragu.',
      ),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Na fazi 2 nema karusela samo sa jedinicama od 2 zlatnika, a na fazi 3 sa jedinicama od 3 zlatnika.',
      ),
      PatchNote(change: NoteChange.buff, text: 'Training Dummy: zdravlje 550 → 650.'),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Novi susreti: Beat Drop, Prismatic Tour, Lucky Treasure, Star Attraction i Superstar.',
      ),
      PatchNote(change: NoteChange.buff, text: 'Advanced Loan: zlato 22 → 24.'),
      PatchNote(change: NoteChange.buff, text: 'Double Trouble: sve statistike 25 → 30.'),
      PatchNote(change: NoteChange.nerf, text: 'Flexible: zdravlje po amblemu 30 → 18.'),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Trait Ladder: uklonjeni pragovi 10, 11 i 12, a nagrade za 9 i 13 su veće.',
      ),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Bloodthirster: posle štita daje još 15% omnivampa; AD i AP 18% → 15%.',
      ),
      PatchNote(change: NoteChange.adjust, text: 'Blue Buff: više ne daje AD i AP, već 10 mane na početku borbe.'),
      PatchNote(
        change: NoteChange.adjust,
        text: 'Crownguard: zdravlje 100 → 150 i 20% jače lečenje i štitovi; AP 20 → 10.',
      ),
      PatchNote(change: NoteChange.adjust, text: 'Deathblade: AD 55% → 60%; umesto pojačanja štete daje još 15% AD.'),
      PatchNote(
        change: NoteChange.adjust,
        text: "Rabadon's Deathcap: AP 55% → 60%; umesto pojačanja štete daje još 15% AP.",
      ),
      PatchNote(change: NoteChange.buff, text: 'Ionic Spark: zdravlje 250 → 350.'),
      PatchNote(change: NoteChange.buff, text: 'Spear of Shojin: AD i AP 15% → 18%.'),
      PatchNote(
        change: NoteChange.adjust,
        text: "Titan's Resolve: na punim stekovima umesto 10% pojačanja štete daje 15% zdravlja.",
      ),
      PatchNote(change: NoteChange.adjust, text: "Vraćaju se artefakti Cappa Juice i Death's Defiance."),
      PatchNote(change: NoteChange.buff, text: "Zhonya's Paradox: nosilac je i nezaustavljiv, ne samo neranjiv."),
    ],
  ),
];
