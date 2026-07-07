import sys
import json
import argparse

# Simple keyword lookup dictionary simulating LLM semantic mapping for styling
THEME_DATABASE = {
    "calm": {
        "primary": {"name": "Soft Blue", "hex": "#D4E6F1", "shade": "70BG 70/131", "brand": "Dulux"},
        "accent": {"name": "Sea Salt", "hex": "#E2E8E4", "shade": "SW 6204", "brand": "Sherwin-Williams"},
        "ceiling": {"name": "Super White", "hex": "#F4F6F7", "shade": "PM-1", "brand": "Benjamin Moore"},
        "wallpaper": "Subtle Linen Texture / Scandinavian Floral",
        "furniture": "Light Oak Wood, Beige Linen fabrics, Matt White accents",
        "decor": "Minimal ceramic vases, warm ambient lights, green leafy plants (Pothos)"
    },
    "bedroom": {
        "primary": {"name": "Tranquil Dawn", "hex": "#D8E4DC", "shade": "45GY 55/052", "brand": "Dulux"},
        "accent": {"name": "Spiced Honey", "hex": "#C69C6D", "shade": "00YY 26/220", "brand": "Dulux"},
        "ceiling": {"name": "Chantilly Lace", "hex": "#F6F6F3", "shade": "OC-65", "brand": "Benjamin Moore"},
        "wallpaper": "Soft Botanical Leaves or Minimalist Beige Waves",
        "furniture": "Teak Wood Bedframe, brass lamps, grey upholstered benches",
        "decor": "Sheer white curtains, textured wool rugs, monochrome framed photographs"
    },
    "luxury": {
        "primary": {"name": "Royal Velvet", "hex": "#2C3E50", "shade": "70BG 07/116", "brand": "Dulux"},
        "accent": {"name": "Gold Medal", "hex": "#D4AF37", "shade": "MET-03", "brand": "Nippon Paint"},
        "ceiling": {"name": "Ivory Lace", "hex": "#FFFDF9", "shade": "SW 7056", "brand": "Sherwin-Williams"},
        "wallpaper": "Deep Metallic Gold Damask or Black Marble with gold veins",
        "furniture": "Dark Walnut wood, velvet chesterfield sofa, marble coffee tables",
        "decor": "Crystal chandeliers, large brass-framed mirrors, satin pillows"
    },
    "minimal": {
        "primary": {"name": "Repose Gray", "hex": "#E0DEC9", "shade": "SW 7015", "brand": "Sherwin-Williams"},
        "accent": {"name": "Iron Ore", "hex": "#3F3F3F", "shade": "SW 7069", "brand": "Sherwin-Williams"},
        "ceiling": {"name": "Pure White", "hex": "#F4F6F6", "shade": "SW 7005", "brand": "Sherwin-Williams"},
        "wallpaper": "Raw Concrete texture or vertical thin wooden slats",
        "furniture": "Low-profile black steel chairs, simple grey oak cabinets",
        "decor": "Single focal canvas, architectural lamps, hidden LED strip lighting"
    },
    "warm": {
        "primary": {"name": "Warm Sand", "hex": "#E5D3B3", "shade": "DEC716", "brand": "Dunn-Edwards"},
        "accent": {"name": "Terracotta", "hex": "#C0392B", "shade": "AP-89", "brand": "Asian Paints"},
        "ceiling": {"name": "Alabaster", "hex": "#F2EFE9", "shade": "SW 7008", "brand": "Sherwin-Williams"},
        "wallpaper": "Textured Ochre grasscloth or brick visualizer",
        "furniture": "Rattan seats, leather armchairs, raw edge wooden tables",
        "decor": "Macrame wall hangings, terracotta pottery, warm Edison bulbs"
    }
}

DEFAULT_RECOMMENDATION = {
    "primary": {"name": "Classic Gray", "hex": "#DCDCDC", "shade": "OC-23", "brand": "Benjamin Moore"},
    "accent": {"name": "Hale Navy", "hex": "#1C2D42", "shade": "HC-154", "brand": "Benjamin Moore"},
    "ceiling": {"name": "Ceiling White", "hex": "#FAFAFA", "shade": "00", "brand": "Generic"},
    "wallpaper": "Modern Geometric Stripes or Textured Canvas",
    "furniture": "Modern Scandinavian furniture with light wood and metal accents",
    "decor": "Potted plants, modern abstract art frames, minimalist throw pillows"
}

def generate_recommendations(prompt, style=None):
    """
    Simulates a natural language processing model that matches room descriptions and styles
    to a curated, realistic paint and wallpaper palette.
    """
    prompt_lower = prompt.lower()
    style_lower = (style or "").lower()
    
    # Matching strategy: find if any keywords exist in prompt or style
    matched_style = None
    for key in THEME_DATABASE.keys():
        if key in prompt_lower or key in style_lower:
            matched_style = key
            break
            
    recommendation = THEME_DATABASE.get(matched_style, DEFAULT_RECOMMENDATION).copy()
    recommendation["user_prompt"] = prompt
    recommendation["selected_style"] = style or "Default Modern"
    
    # Inject color combination suggestions
    recommendation["color_palettes"] = {
        "monochromatic": [
            recommendation["primary"]["hex"],
            adjust_color_brightness(recommendation["primary"]["hex"], -0.15),
            adjust_color_brightness(recommendation["primary"]["hex"], 0.15)
        ],
        "complementary": [
            recommendation["primary"]["hex"],
            get_complementary_hex(recommendation["primary"]["hex"])
        ],
        "analogous": [
            recommendation["primary"]["hex"],
            adjust_color_brightness(recommendation["primary"]["hex"], -0.07),
            recommendation["accent"]["hex"]
        ]
    }
    
    return recommendation

def adjust_color_brightness(hex_str, factor):
    """Simple RGB brightness simulation helper"""
    hex_str = hex_str.lstrip('#')
    try:
        r, g, b = int(hex_str[0:2], 16), int(hex_str[2:4], 16), int(hex_str[4:6], 16)
        r = max(0, min(255, int(r * (1 + factor))))
        g = max(0, min(255, int(g * (1 + factor))))
        b = max(0, min(255, int(b * (1 + factor))))
        return f"#{r:02X}{g:02X}{b:02X}"
    except Exception:
        return f"#{hex_str}"

def get_complementary_hex(hex_str):
    """Inverts the color to get a mock complementary color"""
    hex_str = hex_str.lstrip('#')
    try:
        r, g, b = int(hex_str[0:2], 16), int(hex_str[2:4], 16), int(hex_str[4:6], 16)
        r = 255 - r
        g = 255 - g
        b = 255 - b
        return f"#{r:02X}{g:02X}{b:02X}"
    except Exception:
        return "#123456"

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--prompt", required=True, help="User prompt describing space")
    parser.add_argument("--style", default=None, help="Design style category")
    args = parser.parse_args()
    
    output = generate_recommendations(args.prompt, args.style)
    # Output to stdout as pretty JSON so the Express server can capture it
    print(json.dumps(output, indent=2))
