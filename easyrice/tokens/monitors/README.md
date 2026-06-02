# Per-Monitor Token Overrides

To override layout or theme settings for a specific monitor, create a subfolder with the name of the monitor (as detected by `hyprctl monitors` or Quickshell/Wayland registry, e.g., `eDP-1`, `DP-1`) and add a `tokens.json` file inside it.

For example:
```
tokens/monitors/eDP-1/tokens.json
```

Inside `tokens.json`, specify only the keys you want to override (e.g. `barHeight` or `fontSize`). The shell will merge these with the defaults from `default-tokens.json`.

Example contents of `tokens/monitors/eDP-1/tokens.json`:
```json
{
  "barHeight": 38,
  "fontSize": 10
}
```
