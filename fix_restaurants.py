import json
import os

def fix_restaurants():
    # Read raw data
    with open('temp_caizo_data.txt', 'r') as f:
        raw_data = f.read()
    
    # Wrap in list to make it valid JSON
    # The raw data is like "{...}, {...}", so wrapping in [...] makes it valid
    json_str = f"[{raw_data}]"
    
    try:
        items = json.loads(json_str)
    except json.JSONDecodeError as e:
        print(f"Error parsing raw data: {e}")
        return

    # Transform items
    menu = []
    seen_names = set()
    
    for item in items:
        name = item.get("Item Name")
        if name in seen_names:
            continue
        seen_names.add(name)
        
        menu.append({
            "name": name,
            "description": item.get("Item Description", ""),
            "price": item.get("Price (EGP)", "0"),
            "image": item.get("Item Image", "")
        })

    # Create Caizo restaurant object
    caizo = {
        "name": "Caizo",
        "url": "https://images.deliveryhero.io/image/talabat/MenuItems/2DB47DBFDA89B57EF98B8F014EE2CF74?width=172&amp;height=172",
        "cuisine": "Shawarma, Sandwiches, Beverages",
        "hotline": 1050003993,
        "menu": menu
    }

    # Read existing restaurants
    restaurants_path = 'assets/data/restaurants.json'
    try:
        with open(restaurants_path, 'r') as f:
            restaurants = json.load(f)
    except json.JSONDecodeError as e:
        print(f"Error parsing existing restaurants.json: {e}")
        # If it fails, maybe we can try to fix it by removing the last few lines if they are garbage?
        # But grep said Caizo is not there, so hopefully it's valid.
        return

    # Append new restaurant
    restaurants.append(caizo)

    # Write back
    with open(restaurants_path, 'w') as f:
        json.dump(restaurants, f, indent=4)
    
    print("Successfully added Caizo to restaurants.json")

if __name__ == "__main__":
    fix_restaurants()
