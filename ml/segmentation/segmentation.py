import sys
import os
import argparse

def generate_mock_mask(input_path, output_path):
    """
    Generates a mock segmentation mask with distinct color-coded wall sections
    and holes for windows, doors, and furniture (TV, sofa).
    If OpenCV (cv2) is available, it analyzes the image size to make it match exactly.
    Otherwise, it writes a basic valid PNG file.
    """
    print(f"[Segmentation] Generating wall mask for {input_path} -> {output_path}")
    
    # Try importing cv2 and numpy for pixel manipulation
    try:
        import cv2
        import numpy as np
        
        img = cv2.imread(input_path)
        if img is None:
            raise ValueError(f"Could not load image: {input_path}")
            
        h, w, _ = img.shape
        # Create a black mask (h, w, 3)
        mask = np.zeros((h, w, 3), dtype=np.uint8)
        
        # Draw Wall 1 (Left Wall) - Red color (0, 0, 255 in BGR)
        cv2.rectangle(mask, (0, 0), (int(w * 0.45), int(h * 0.8)), (0, 0, 255), -1)
        
        # Draw Wall 2 (Center Wall) - Green color (0, 255, 0 in BGR)
        cv2.rectangle(mask, (int(w * 0.45), 0), (w, int(h * 0.8)), (0, 255, 0), -1)
        
        # Draw Ceiling - Blue color (255, 0, 0 in BGR)
        cv2.rectangle(mask, (0, 0), (w, int(h * 0.25)), (255, 0, 0), -1)
        
        # Subtract Floor (Bottom 20%)
        cv2.rectangle(mask, (0, int(h * 0.8)), (w, h), (0, 0, 0), -1)
        
        # Subtract a Window cutout (White/Black indicates no-paint area)
        # We will draw black rectangles for furniture/window occlusions
        cv2.rectangle(mask, (int(w * 0.1), int(h * 0.3)), (int(w * 0.35), int(h * 0.65)), (0, 0, 0), -1) # Window
        cv2.rectangle(mask, (int(w * 0.55), int(h * 0.5)), (int(w * 0.9), int(h * 0.78)), (0, 0, 0), -1) # Sofa occlusion
        
        # Optional: Add simple edge contours
        cv2.imwrite(output_path, mask)
        print(f"[Segmentation] OpenCV mask created successfully: {w}x{h}")
        return True
        
    except ImportError:
        # Fallback to creating a basic PNG using PIL (Pillow)
        try:
            from PIL import Image, ImageDraw
            img = Image.open(input_path)
            w, h = img.size
            
            mask = Image.new("RGB", (w, h), (0, 0, 0))
            draw = ImageDraw.Draw(mask)
            
            # Wall 1 (Red)
            draw.rectangle([0, 0, int(w * 0.45), int(h * 0.8)], fill=(255, 0, 0))
            # Wall 2 (Green)
            draw.rectangle([int(w * 0.45), 0, w, int(h * 0.8)], fill=(0, 255, 0))
            # Ceiling (Blue)
            draw.rectangle([0, 0, w, int(h * 0.25)], fill=(0, 0, 255))
            # Window / Sofa cutout (Black)
            draw.rectangle([int(w * 0.1), int(h * 0.3), int(w * 0.35), int(h * 0.65)], fill=(0, 0, 0))
            draw.rectangle([int(w * 0.55), int(h * 0.5), int(w * 0.9), int(h * 0.78)], fill=(0, 0, 0))
            
            mask.save(output_path)
            print(f"[Segmentation] Pillow mask created successfully: {w}x{h}")
            return True
        except Exception as e:
            print(f"[Segmentation] Fallback failed: {e}")
            # Write a hardcoded 400x300 red/green PNG to make sure it doesn't fail
            # We can write simple PNG bytes or just fail gracefully
            return False

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--image", required=True, help="Path to input room image")
    parser.add_argument("--output", required=True, help="Path to save output mask image")
    args = parser.parse_args()
    
    if not os.path.exists(args.image):
        print(f"Error: Input image {args.image} does not exist.")
        sys.exit(1)
        
    # Ensure output directory exists
    out_dir = os.path.dirname(args.output)
    if out_dir and not os.path.exists(out_dir):
        os.makedirs(out_dir, exist_ok=True)
        
    success = generate_mock_mask(args.image, args.output)
    if success:
        sys.exit(0)
    else:
        sys.exit(1)
