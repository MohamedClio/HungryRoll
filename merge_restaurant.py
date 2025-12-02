import json
import os

# Source and target files
source_file = 'assets/data/Thunderbit_e868da_20251129_011257.json'
target_file = 'assets/data/restaurants.json'

def transform_and_merge():
    # 1. Load the new data
    try:
        with open(source_file, 'r') as f:
            new_data_items = json.load(f)
    except FileNotFoundError:
        print(f"Error: Source file {source_file} not found.")
        return

    # 2. Transform into Restaurant schema
    # Inferring restaurant details based on content
    restaurant_name = "Sultan Saray"
    cuisine = "Turkish, Grills"
    
    menu = []
    for item in new_data_items:
        menu_item = {
            "name": item.get("Item Name", ""),
            "description": item.get("Item Description", ""),
            "price": item.get("Price (EGP)", "0.0"),
            "image": item.get("Item Image", "")
        }
        menu.append(menu_item)

    new_restaurant = {
        "name": restaurant_name,
        "url": "", # Placeholder
        "cuisine": cuisine,
        "hotline": None,
        "menu": menu,
        "latitude": 30.0444, # Default Cairo location
        "longitude": 31.2357
    }

    # 3. Load existing restaurants
    try:
        with open(target_file, 'r') as f:
            existing_restaurants = json.load(f)
    except FileNotFoundError:
        print(f"Error: Target file {target_file} not found.")
        return

    # 4. Append and Save
    # Check if restaurant already exists to avoid duplicates (optional but good practice)
    exists = False
    for r in existing_restaurants:
        if r['name'] == restaurant_name:
            print(f"Restaurant '{restaurant_name}' already exists. Updating menu instead of appending.")
            r['menu'] = menu # Update menu if exists
            exists = True
            break
    
    if not exists:
        existing_restaurants.append(new_restaurant)
        print(f"Added new restaurant: {restaurant_name}")

    with open(target_file, 'w') as f:
        json.dump(existing_restaurants, f, indent=4)
    
    print("Merge complete.")

if __name__ == "__main__":
    transform_and_merge()
