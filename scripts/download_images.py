import os
from bing_image_downloader import downloader

# ---------------------------------------------------------
# CONFIGURATION
# ---------------------------------------------------------

# List of landmarks you want to download images for.
# Add or remove items from this list as needed.
LANDMARKS = [
    # "Taj Mahal Agra", (Done)
    # "Red Fort Delhi", (Done)
    # "Golden Temple Amritsar", (Done)
    # "Meenakshi Temple Madurai", (Done)
    # "Mysore Palace Mysuru", (Done)
    # "Gateway of India Mumbai", (Skipped - stuck at 47/50)
    "Varanasi Ghats Varanasi",
    "Qutub Minar Delhi",
    "Hawa Mahal Jaipur",
    "India Gate New Delhi"
]

# Number of images to download per landmark
IMAGES_PER_LANDMARK = 50

# Directory where images will be saved
OUTPUT_DIR = 'dataset'

# ---------------------------------------------------------
# SCRIPT
# ---------------------------------------------------------

def download_landmark_images():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    output_path = os.path.join(base_dir, OUTPUT_DIR)

    print(f"Starting download for {len(LANDMARKS)} landmarks...")
    print(f"Images will be saved to: {output_path}\n")

    for index, landmark in enumerate(LANDMARKS):
        print(f"[{index + 1}/{len(LANDMARKS)}] Downloading images for: {landmark}")
        
        try:
            downloader.download(
                landmark, 
                limit=IMAGES_PER_LANDMARK, 
                output_dir=output_path, 
                adult_filter_off=True, 
                force_replace=False, 
                timeout=60,
                verbose=False
            )
            print(f"Successfully downloaded {landmark}.\n")
        except Exception as e:
            print(f"Error downloading {landmark}: {e}\n")

    print("All downloads completed!")

if __name__ == "__main__":
    download_landmark_images()
