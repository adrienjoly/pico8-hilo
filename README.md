# pico8-hilo

- [règle du jeu de société Hilo](http://jeuxstrategieter.free.fr/Hilo_complet.php)
- Similar game: [Skyjo - Play Skyjo online](https://skyjo.net/)

## state machine

```mermaid
stateDiagram-v2
    [*] --> Player1
    Player1 --> SelectedLastCard: use card from last turn
    SelectedLastCard --> Player1: undo
    SelectedLastCard --> Player2: replace a card on grid
    Player1 --> DrewNewCard: pick a card from deck
    DrewNewCard --> Player2: replace a card on grid
    DrewNewCard --> DiscardedNewCard: don't use the card
    DiscardedNewCard --> Player2: reveal a card of grid
    DiscardedNewCard --> DrewNewCard: use card from deck
    Player2 --> Player1: is done playing
    Player1 --> EndOfGame: when all players are done
    Player2 --> EndOfGame: when all players are done
    EndOfGame --> [*]
```

## Development

- You can develop with VSCode. Install [that extension](https://marketplace.visualstudio.com/items?itemName=PollywogGames.pico8-ls) for syntax highlighting in p8 files.
- In PICO-8, use the FOLDER command to find out from which directory the p8 files are loaded. (usually: `"$HOME/Library/Application Support/pico-8/carts"`)
- After cloning this repo, you can create a symbolic link in that directory:
    ```sh
    $ ln -sfv "$PWD/hilo.p8" "$HOME/Library/Application Support/pico-8/carts"
    ```
- Or run the cloned file directly in PICO-8, using that command:
    ```sh
    $ /Applications/PICO-8.app/Contents/MacOS/pico8 -root_path "$PWD" -run "$PWD/hilo.p8"
    ```
- While testing the game in PICO-8, press CTRL-R to reload it after making changes.

## Reference documentation

- [PICO-8 manual](https://www.lexaloffle.com/dl/docs/pico-8_manual.html)
- [PICO-8 cheatsheet](https://www.lexaloffle.com/bbs/?tid=54246)
- [PICO-8 tutorial](https://www.youtube.com/playlist?list=PLavIQQGm3RCmPt93jcg4LEQTvoZRFf9l0) (YouTube playlist by SpaceCat)
