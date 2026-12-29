# Database design

The academic project models speedcubing competitions and their results. The intended users are organizers, competitors and people interested in rankings and times.

## Tables

| Original name | English name | Purpose |
| --- | --- | --- |
| Turniirid | Tournaments | Competition name, location and dates |
| Alad | Events | Competition disciplines |
| Voorud | Rounds | Tournament, event, stage and result format |
| Osalejad | Competitors | Competitor registration information |
| Osalused | Entries | Competitor participation and round result |
| Katsed | Attempts | Individual solve times, statuses and penalties |

The original report documents functional dependencies for the six relations and checks the third normal form.

## Relationships and constraints

- A tournament can contain multiple rounds; each round belongs to one tournament.
- An event can appear in multiple rounds; each round belongs to one event.
- A competitor can participate in many rounds, and a round can have many competitors. The entry table implements this many-to-many relationship.
- An entry can contain several attempts; each attempt belongs to one entry.
- Unique constraints prevent duplicate competitor-round entries, duplicate round stages for the same tournament and event, and duplicate attempt numbers within an entry.

## Reporting functions

| SQL function | Result |
| --- | --- |
| `f_osaleja_tulemused` | All round results for a specified competitor |
| `f_ala_parimad` | Five best valid round-result rows for a specified event |
| `f_ala_parimad_yksiktulemused` | Five best valid individual attempts for a specified event |
| `f_vooru_edetabel` | Leaderboard for one round |

## Academic prototype limitations

The SQL was recovered from the original project report; identifiers and logic are retained. The demo data and diagram are new portfolio documentation.

- The original Ao5 query handles five valid attempts or four valid attempts plus one DNF by removing the fastest valid attempt and averaging the next three. However, the procedure does not enforce the maximum attempt count, allowed statuses, or a valid time for every successful attempt. Additional constraints and explicit tests are needed before relying on it in a real competition.
- The prototype does not enforce every business rule through database constraints (for example status, format and permitted penalty values); it should not be used for official results without further validation.
- The original identifiers include an ID-code field. The portfolio demonstration uses clearly fictional strings, not real personal identifiers.
- The original report is not included in this public repository; the SQL and design description are presented with attribution to both project authors.
