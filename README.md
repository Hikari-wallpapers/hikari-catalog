# hikari-catalog

Open-source community wallpaper catalog manifest for **[Hikari](https://github.com/Hikari-wallpapers/hikari-macos)** (macOS live wallpaper engine).

## Usage in Hikari

Paste the raw URL of `catalog.json` (or your GitHub Pages mirror) into **Hikari → Discover → JSON catalog URL**:

```
https://raw.githubusercontent.com/Hikari-wallpapers/hikari-catalog/main/catalog.json
```

## Contributing a Wallpaper

1. Only submit **CC0 / MIT / freely redistributable** seamless loops or built-in shader references.
2. Add an entry to `catalog.json`.
3. Run `python3 scripts/validate.py` to validate schema and URLs.
4. Open a Pull Request.
