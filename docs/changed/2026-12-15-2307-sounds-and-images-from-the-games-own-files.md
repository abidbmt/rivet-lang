# Sounds and images from the game's own files

An id was copied by hand from the site that gave it. `rivet assets` uploads the file and keeps its id. [Sounds and images from the game's files](../guides/assets.md#sounds-and-images-from-the-games-files)

```rivet,before
asset struct Bell {
    @id(75946704103621, volume: 0.8)
    chime: Sound
}
```

```rivet,piece
asset struct Bell {
    @file("sounds/chime.wav", volume: 0.8)
    chime: Sound
}
```
