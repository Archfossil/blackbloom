# Playing online

One machine **hosts**: it runs the game, and everyone else **joins** it by its address. Each machine can bring up to four players on one screen (chosen in the host's lobby). Everyone plays every place: the dungeons, the road and the towns. The host's menus show on every screen; each player chooses their own hero and packs their own backpack.

## Before you start

- **The same build.** Everyone needs exactly the same version of the game. The host's Online screen shows a build number; a guest on another one is turned away with both numbers.
- **The port.** The game uses port **24565** (UDP).

## Hosting

1. Title screen > **New Party** (or **Load Game**) > **Online** > **Host a game**.
2. The first time, Windows Firewall asks whether to let the game through. Allow it on private networks (and public ones too, if you're hosting over the internet).
3. The lobby now shows the addresses guests can use on your home network (192.168..., 10...). Tell your guests one of them.
4. **Continue** from the lobby to the party table: choose your heroes and companions, then where to start. Guests who have joined choose their own heroes on their own screens when the party sets out.

### Over the internet

Guests outside your home network need your **public address**, and your router has to send port 24565 to your machine:

1. Find your machine's home-network address on the Online screen (for example 192.168.1.20).
2. In your router's settings, forward **UDP port 24565** to that address. (Routers call this "port forwarding" or "virtual server".)
3. Your public address is on your router's status page. Give guests that one.

Try it on your home network first: if that works and the internet doesn't, it's the port forwarding.

## Joining

1. Title screen > **New Party** (or **Load Game**, to bring a saved party's heroes) > **Online** > **Join a game**.
2. Type the host's address. Leave the port at 24565 unless the host changed it.
3. Wait at the "Connecting" screen. When the host chooses a contract, you choose your hero.

If it can't connect, the game lists the usual causes: a wrong address, the port not forwarded, the host's firewall, or different builds.

## While you play

- The host's machine runs the game: if the host leaves, everyone's game ends.
- If a guest drops out, their hero stays with the party, played by the AI.
- Your heroes are kept on your own machine. The Estate, Holdings and Lines are the host's.
