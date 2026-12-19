# hikari-catalog

Open-source community wallpaper catalog manifest for **[Hikari](https://github.com/Hikari-wallpapers/hikari-macos)** (macOS live wallpaper engine).

## Usage in Hikari

Paste the raw URL of `catalog.json` (or your GitHub Pages mirror) into **Hikari → Discover → JSON catalog URL**:

```
https://raw.githubusercontent.com/Hikari-wallpapers/hikari-catalog/main/catalog.json
```

## Custom `.metal` Shaders

Community shaders live in `shaders/` and expose `fullscreenVertex` + `customFragment`.
Example: [`shaders/sunset_pulse.metal`](shaders/sunset_pulse.metal) — import it directly inside **Hikari → Gallery → + → Create / import .metal shader…**.

## Contributing a Wallpaper

1. Only submit **CC0 / MIT / freely redistributable** seamless loops, custom `.metal` shaders, or built-in shader references.
2. Add an entry to `catalog.json`.
3. Run `python3 scripts/validate.py --check-urls` to validate schema and live HTTPS links.
4. Open a Pull Request.
