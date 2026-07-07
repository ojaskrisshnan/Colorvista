import sys
import os
import argparse

def stitch_images(image_paths, output_path):
    """
    Stitches a list of images into a panorama.
    If OpenCV is available, it uses cv2.Stitcher.
    Otherwise, it concatenates them side-by-side.
    """
    print(f"[Panorama] Stitching {len(image_paths)} images -> {output_path}")
    
    if not image_paths:
        print("Error: No images provided for stitching.")
        return False
        
    try:
        import cv2
        import numpy as np
        
        images = []
        for path in image_paths:
            img = cv2.imread(path)
            if img is not None:
                images.append(img)
            else:
                print(f"[Panorama] Warning: Could not read {path}")
                
        if len(images) < 2:
            print("Error: Need at least 2 valid images to stitch.")
            return False
            
        # Try to use OpenCV Stitcher
        # Note: in OpenCV 4+, Stitcher_create is used
        stitcher = cv2.Stitcher_create() if hasattr(cv2, 'Stitcher_create') else cv2.createStitcher()
        status, stitched = stitcher.stitch(images)
        
        if status == cv2.Stitcher_OK:
            cv2.imwrite(output_path, stitched)
            print("[Panorama] OpenCV stitching succeeded!")
            return True
        else:
            print(f"[Panorama] OpenCV stitching failed with status code {status}. Falling back to side-by-side stitch.")
            # Fallback to side-by-side resize and stack
            h_min = min(img.shape[0] for img in images)
            resized = [cv2.resize(img, (int(img.shape[1] * h_min / img.shape[0]), h_min)) for img in images]
            stitched_fallback = np.hstack(resized)
            cv2.imwrite(output_path, stitched_fallback)
            print("[Panorama] OpenCV fallback (horizontal stack) succeeded.")
            return True
            
    except ImportError:
        try:
            from PIL import Image
            images = [Image.open(path) for path in image_paths]
            
            # Find minimum height
            min_h = min(img.size[1] for img in images)
            
            # Resize keeping aspect ratio
            resized = []
            for img in images:
                aspect = img.size[0] / img.size[1]
                new_w = int(min_h * aspect)
                resized.append(img.resize((new_w, min_h), Image.Resampling.LANCZOS))
                
            total_width = sum(img.size[0] for img in resized)
            panorama = Image.new("RGB", (total_width, min_h))
            
            x_offset = 0
            for img in resized:
                panorama.paste(img, (x_offset, 0))
                x_offset += img.size[0]
                
            panorama.save(output_path)
            print("[Panorama] Pillow stitching (horizontal stack) succeeded.")
            return True
        except Exception as e:
            print(f"[Panorama] Stitching failed: {e}")
            return False

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--images", nargs="+", required=True, help="List of images to stitch")
    parser.add_argument("--output", required=True, help="Path to save stitched panorama")
    args = parser.parse_args()
    
    success = stitch_images(args.images, args.output)
    if success:
        sys.exit(0)
    else:
        sys.exit(1)
