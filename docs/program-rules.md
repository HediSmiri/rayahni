# Program rules

Implemented in `lib/engine/engine.dart`, covered by `test/engine_test.dart`.

## Before a program

1. Any "yes" to a safety question means no exercises, only where to get help. For
   "see a doctor first" questions, someone whose doctor already agreed to gentle
   exercise can go on. There is no way past an urgent or emergency sign.
2. Head, chest and abdomen are referral only.
3. Heart disease, osteoporosis, recent surgery, pregnancy, cancer or an
   uncontrolled illness need a doctor's agreement first.
4. Adults only.

## Choosing exercises

An exercise is left out when:

- it loads another painful area it is not meant for;
- it needs the floor or good balance and the person said that is difficult;
- it carries high load and the person has a BMI of 30 or more, or is inactive and
  still at level 1;
- it bends or arches the lower back in the direction that makes the pain worse.
  When the person is not sure, both directions are left out;
- the person said it hurts.

If nothing suitable remains for an area, the app says so and suggests a
professional.

## Building a session

- The worst area gets half of the time, the others share the rest.
- Order: mobility, stretches, strengthening, then one stretch to cool down.
- Dose: about half of the source's at level 1, all of it at level 3, never more.
- A "hard day" session is three minutes without strengthening.

## After a session

| Report | Effect |
| --- | --- |
| Pain rose in any area | One level down. At level 1, strengthening for that area is dropped |
| Pain rose twice in a row | Program stops, safety questions again, see a doctor |
| Session felt hard | One level down |
| Two comfortable sessions in a row | One level up, at most 3 |

These rules are our own cautious choices around the cited exercises. They have not
been reviewed by a health professional.
