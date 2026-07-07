import sys
import os
import argparse

def generate_mock_depth(input_path, output_path):
    """
    Generates a mock grayscale depth map representing 3D coordinates.
    Far away points (e.g. wall corners) are darker.
    Near points (e.g. center floor) are brighter.
    """
    print(f"[Depth Estimation] Generating depth map for {input_path} -> {output_path}")
    
    try:
        import cv2
        import numpy as np
        
        img = cv2.imread(input_path, cv2.IMREAD_GRAYSCALE)
        if img is None:
            raise ValueError(f"Could not load image: {input_path}")
            
        h, w = img.shape
        # Create a gradient depth map simulating a 3D perspective room
        # Bottom floor is closer (high values, white)
        # Ceiling corners are far (low values, dark grey)
        depth = np.zeros((h, w), dtype=np.uint8)
        
        for y in range(h):
            # Calculate gradient from top to bottom
            val = int((y / h) * 255)
            depth[y, :] = val
            
        # Add side perspective gradients (closer towards center bottom)
        for x in range(w):
            center_dist = abs(x - w/2) / (w/2)
            for y in range(h):
                val = int((1 - center_dist) * (y / h) * 255)
                depth[y, x] = clip(val)
                
        cv2.imwrite(output_path, depth)
        print(f"[Depth Estimation] Depth map created via OpenCV: {w}x{h}")
        return True
        
    except ImportError:
        try:
            from PIL import Image, ImageDraw
            img = Image.open(input_path)
            w, h = img.size
            
            depth = Image.new("L", (w, h), 0)
            draw = ImageDraw.Draw(depth)
            
            # Simple vertical gradient mapping
            for y in range(h):
                color = int((y / h) * 255)
                draw.line([(0, y), (w, y)], fill=color)
                
            depth.save(output_path)
            print(f"[Depth Estimation] Depth map created via Pillow: {w}x{h}")
            return True
        except Exception as e:
            print(f"[Depth Estimation] Fallback failed: {e}")
            return False

def clip(val):
    return max(0, min(255, int(val)))

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--image", required=True, help="Path to input room image")
    parser.add_argument("--output", required=True, help="Path to save output depth map")
    args = parser.parse_args()
    
    if not os.path.exists(args.image):
        print(f"Error: Input image {args.image} does not exist.")
        sys.exit(1)
        
    # Ensure output directory exists
    out_dir = os.path.dirname(args.output)
    if out_dir and not os.path.exists(out_dir):
        os.makedirs(out_dir, exist_ok=True)
        
    success = generate_mock_depth(args.image, args.output)
    if success:
        sys.exit(0)
    else:
        sys.exit(1)
