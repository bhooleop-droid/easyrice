#!/usr/bin/env python3
import sys
import os
import json
import argparse
import random
import colorsys
from typing import List, Tuple, Dict

# Purpose: Dynamic Material You style theme generator for EasyRice
# Extracts dominant colors from wallpaper using Pillow and generates QML-friendly JSON.

def rgb_to_hex(rgb: Tuple[int, int, int]) -> str:
    return "#{:02x}{:02x}{:02x}".format(
        max(0, min(255, int(rgb[0]))),
        max(0, min(255, int(rgb[1]))),
        max(0, min(255, int(rgb[2])))
    )

def hex_to_rgb(hex_str: str) -> Tuple[int, int, int]:
    hex_str = hex_str.lstrip('#')
    return tuple(int(hex_str[i:i+2], 16) for i in (0, 2, 4)) # type: ignore

def generate_palette(seed_rgb: Tuple[int, int, int]) -> Dict[str, str]:
    # Convert seed to HSL
    r, g, b = [x / 255.0 for x in seed_rgb]
    h, l, s = colorsys.rgb_to_hls(r, g, b)

    # Helper to convert HSL back to hex
    def hsl_to_hex(h_val: float, s_val: float, l_val: float) -> str:
        # Clamp values
        s_val = max(0.0, min(1.0, s_val))
        l_val = max(0.0, min(1.0, l_val))
        rgb = colorsys.hls_to_rgb(h_val, l_val, s_val)
        return rgb_to_hex((int(rgb[0] * 255), int(rgb[1] * 255), int(rgb[2] * 255)))

    # Shift HSL to construct dark material theme
    # Target high-contrast dark theme
    palette = {
        "primary": hsl_to_hex(h, 0.55, 0.72),
        "onPrimary": hsl_to_hex(h, 0.60, 0.12),
        "primaryContainer": hsl_to_hex(h, 0.45, 0.22),
        "onPrimaryContainer": hsl_to_hex(h, 0.50, 0.85),
        "secondary": hsl_to_hex(h, 0.30, 0.68),
        "onSecondary": hsl_to_hex(h, 0.30, 0.15),
        "background": hsl_to_hex(h, 0.22, 0.06),
        "onBackground": hsl_to_hex(h, 0.10, 0.88),
        "surface": hsl_to_hex(h, 0.18, 0.11),
        "onSurface": hsl_to_hex(h, 0.08, 0.92),
        "surfaceVariant": hsl_to_hex(h, 0.25, 0.18),
        "onSurfaceVariant": hsl_to_hex(h, 0.15, 0.82),
        "outline": hsl_to_hex(h, 0.20, 0.32),
        "border": hsl_to_hex(h, 0.18, 0.20),
        "error": "#fda4af",
        "onError": "#4c0519",
        "success": "#86efac",
        "onSuccess": "#052e16"
    }

    return palette

def kmeans(pixels: List[Tuple[int, int, int]], k: int, max_iters: int = 15) -> List[Tuple[int, int, int]]:
    if not pixels:
        return [(120, 120, 120)]
    
    # Initialize random centroids
    centroids = random.sample(pixels, min(k, len(pixels)))
    
    for _ in range(max_iters):
        # Assignment step
        clusters: List[List[Tuple[int, int, int]]] = [[] for _ in range(k)]
        for pixel in pixels:
            # Find nearest centroid
            distances = []
            for c in centroids:
                dist = sum((pixel[i] - c[i]) ** 2 for i in range(3))
                distances.append(dist)
            nearest = distances.index(min(distances))
            clusters[nearest].append(pixel)
            
        # Update step
        new_centroids = []
        for i in range(k):
            if not clusters[i]:
                # If cluster is empty, keep previous centroid
                new_centroids.append(centroids[i])
                continue
            # Calculate mean
            mean_r = sum(p[0] for p in clusters[i]) // len(clusters[i])
            mean_g = sum(p[1] for p in clusters[i]) // len(clusters[i])
            mean_b = sum(p[2] for p in clusters[i]) // len(clusters[i])
            new_centroids.append((mean_r, mean_g, mean_b))
            
        if new_centroids == centroids:
            break
        centroids = new_centroids
        
    # Count cluster sizes and sort centroids by cluster density
    cluster_counts = [len(c) for c in clusters]
    sorted_centroids = [centroids[i] for i in sorted(range(k), key=lambda x: cluster_counts[x], reverse=True)]
    return sorted_centroids

def main() -> None:
    parser = argparse.ArgumentParser(description="Extract colors from wallpaper for EasyRice theme.")
    parser.add_argument("wallpaper", help="Path to the wallpaper image file")
    parser.add_argument("--output", "-o", help="Output file path", default=None)
    args = parser.parse_args()

    # Verify dependency Pillow (PIL)
    try:
        from PIL import Image
    except ImportError:
        print("[ERROR] Pillow (python3-pillow) is not installed.", file=sys.stderr)
        sys.exit(2)

    if not os.path.exists(args.wallpaper):
        print(f"[ERROR] Wallpaper file not found: {args.wallpaper}", file=sys.stderr)
        sys.exit(1)

    try:
        # Load and resize wallpaper to speed up clustering
        img = Image.open(args.wallpaper)
        img = img.resize((100, 100))
        img_rgb = img.convert("RGB")
        pixels = list(img_rgb.getdata())

        # Extract top 5 dominant colors
        dominant_colors = kmeans(pixels, k=5)
        # Use primary dominant color as the seed
        seed_color = dominant_colors[0]

        # Avoid choosing pure black or pure white as seed color
        for color in dominant_colors:
            luminance = (0.299 * color[0] + 0.587 * color[1] + 0.114 * color[2]) / 255.0
            if 0.15 < luminance < 0.85:
                seed_color = color
                break

        # Generate colors dictionary
        colors_scheme = generate_palette(seed_color)

        # Output path
        if args.output:
            output_path = args.output
        else:
            # Default location: themes/schemes/dynamic.json
            script_dir = os.path.dirname(os.path.abspath(__file__))
            output_path = os.path.join(script_dir, "schemes", "dynamic.json")

        # Ensure parent folder exists
        os.makedirs(os.path.dirname(output_path), exist_ok=True)

        with open(output_path, "w") as f:
            json.dump(colors_scheme, f, indent=2)

        print(f"[SUCCESS] Dynamic colors theme generated at: {output_path}")
        print(f"Seed Color: {rgb_to_hex(seed_color)}")
        sys.exit(0)

    except Exception as e:
        print(f"[ERROR] Failed to generate colors scheme: {e}", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    main()
