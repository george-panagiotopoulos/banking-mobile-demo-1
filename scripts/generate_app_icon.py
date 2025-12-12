#!/usr/bin/env python3
"""
Generate NexusBank App Icon
A futuristic nexus-themed icon with interconnected nodes
"""

from PIL import Image, ImageDraw, ImageFilter, ImageFont
import math
import os

def create_nexus_icon(size=1024):
    # Create base image with dark gradient background
    img = Image.new('RGB', (size, size), '#0A0E1A')
    draw = ImageDraw.Draw(img)

    # Draw radial gradient background
    center = size // 2
    for r in range(size // 2, 0, -1):
        # Dark blue to purple gradient
        ratio = r / (size // 2)
        red = int(10 + (26 - 10) * (1 - ratio))
        green = int(14 + (15 - 14) * (1 - ratio))
        blue = int(26 + (53 - 26) * (1 - ratio))
        color = (red, green, blue)
        draw.ellipse([center - r, center - r, center + r, center + r], fill=color)

    # Nexus parameters
    node_radius = size // 12
    center_radius = size // 6
    outer_radius = size // 3

    # Calculate node positions (6 outer nodes in hexagon + center)
    nodes = [(center, center)]  # Center node
    for i in range(6):
        angle = math.radians(60 * i - 90)  # Start from top
        x = center + int(outer_radius * math.cos(angle))
        y = center + int(outer_radius * math.sin(angle))
        nodes.append((x, y))

    # Draw connection lines with glow effect
    line_color_cyan = (0, 245, 255)
    line_color_purple = (139, 92, 246)

    # Create a separate layer for glow effects
    glow_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow_layer)

    # Draw glowing connections from center to outer nodes
    for i in range(1, 7):
        # Alternate colors
        color = line_color_cyan if i % 2 == 0 else line_color_purple

        # Draw thick glow line
        for thickness in range(20, 0, -2):
            alpha = int(30 * (thickness / 20))
            glow_color = (*color, alpha)
            glow_draw.line([nodes[0], nodes[i]], fill=glow_color, width=thickness)

        # Draw solid line
        draw.line([nodes[0], nodes[i]], fill=color, width=4)

    # Draw connections between adjacent outer nodes
    for i in range(1, 7):
        next_i = (i % 6) + 1
        color = line_color_purple if i % 2 == 0 else line_color_cyan

        # Glow
        for thickness in range(16, 0, -2):
            alpha = int(25 * (thickness / 16))
            glow_color = (*color, alpha)
            glow_draw.line([nodes[i], nodes[next_i]], fill=glow_color, width=thickness)

        draw.line([nodes[i], nodes[next_i]], fill=color, width=3)

    # Apply glow layer
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=8))
    img = Image.alpha_composite(img.convert('RGBA'), glow_layer)
    draw = ImageDraw.Draw(img)

    # Draw outer nodes with glow
    for i, (x, y) in enumerate(nodes[1:], 1):
        # Node glow
        for r in range(node_radius + 20, node_radius, -2):
            alpha = int(60 * ((node_radius + 20 - r) / 20))
            color = line_color_cyan if i % 2 == 0 else line_color_purple
            glow_color = (*color, alpha)
            draw.ellipse([x - r, y - r, x + r, y + r], fill=glow_color)

        # Node background
        draw.ellipse([x - node_radius, y - node_radius, x + node_radius, y + node_radius],
                     fill=(20, 30, 50))

        # Node border
        color = line_color_cyan if i % 2 == 0 else line_color_purple
        draw.ellipse([x - node_radius, y - node_radius, x + node_radius, y + node_radius],
                     outline=color, width=4)

        # Inner glow
        inner_r = node_radius - 8
        draw.ellipse([x - inner_r, y - inner_r, x + inner_r, y + inner_r],
                     fill=(30, 40, 60))

    # Draw center node (larger, special)
    cx, cy = nodes[0]

    # Center glow
    for r in range(center_radius + 40, center_radius, -3):
        alpha = int(80 * ((center_radius + 40 - r) / 40))
        glow_color = (0, 245, 255, alpha)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=glow_color)

    # Center node gradient background
    for r in range(center_radius, 0, -2):
        ratio = r / center_radius
        # Cyan to purple gradient
        red = int(0 + 139 * (1 - ratio))
        green = int(245 * ratio + 92 * (1 - ratio))
        blue = int(255 * ratio + 246 * (1 - ratio))
        color = (red, green, blue)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)

    # Draw "N" in center
    try:
        # Try to use a bold system font
        font_size = center_radius
        font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", font_size)
    except:
        font = ImageFont.load_default()

    # Draw N with shadow
    text = "N"
    bbox = draw.textbbox((0, 0), text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    text_x = cx - text_width // 2
    text_y = cy - text_height // 2 - 10

    # Shadow
    draw.text((text_x + 3, text_y + 3), text, fill=(0, 0, 0, 128), font=font)
    # Main text
    draw.text((text_x, text_y), text, fill=(255, 255, 255), font=font)

    # Add subtle outer ring
    ring_radius = int(size * 0.42)
    for thickness in range(8, 0, -1):
        alpha = int(40 * (thickness / 8))
        ring_color = (0, 245, 255, alpha)
        draw.ellipse([cx - ring_radius - thickness, cy - ring_radius - thickness,
                      cx + ring_radius + thickness, cy + ring_radius + thickness],
                     outline=ring_color, width=2)

    return img.convert('RGB')


def main():
    # Get the script directory
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_dir = os.path.dirname(script_dir)

    # Output path
    icon_dir = os.path.join(project_dir, "Resources", "Assets.xcassets", "AppIcon.appiconset")

    print("Generating NexusBank App Icon...")

    # Generate 1024x1024 icon
    icon = create_nexus_icon(1024)

    # Save the icon
    icon_path = os.path.join(icon_dir, "AppIcon.png")
    icon.save(icon_path, "PNG", quality=95)
    print(f"Saved: {icon_path}")

    # Update Contents.json to reference the new icon
    contents_json = '''{
  "images" : [
    {
      "filename" : "AppIcon.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}'''

    contents_path = os.path.join(icon_dir, "Contents.json")
    with open(contents_path, 'w') as f:
        f.write(contents_json)
    print(f"Updated: {contents_path}")

    print("\nApp icon generated successfully!")
    print("Rebuild the app in Xcode to see the new icon.")


if __name__ == "__main__":
    main()
