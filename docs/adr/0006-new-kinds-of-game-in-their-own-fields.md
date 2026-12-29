# New kinds of game go in their own fields of `games.json`

v2.0.0 reads a Store as a number from 0 to 5 and treats a file with any other number as corrupt: it starts with defaults, and its next save erases the Manual Games and exe choices. That version is already published, so it cannot be fixed for those who have it. Games from new Stores, Ports and Emulators are therefore written in fields of their own, which v1.2.0 and v2.0.0 ignore, and `manualGames` and `detectedGames` keep only Stores 0 to 5. Someone who goes back loses only what is new.

The obvious alternative, adding values to the Store list, was rejected for that reason. A tolerant reader alone would not help, because the version that has to be tolerant is the old one.
